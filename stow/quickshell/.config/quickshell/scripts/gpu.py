"""gpu.py: GPU numbers for any vendor, used by scripts/barstat (bar %) and scripts/sysinfo (popup).

  usage()        -> int | None     overall % for the bar (None: no GPU / not available without sampling)
  info(dt=0.5)   -> dict           the popup: {"title", "bars", "stats", "note", "procs"}
                                   bars/stats only hold what the card + driver report: a metric that is not
                                   supported is left out (the popup then has no bar for it)

Backends, picked by the first GPU found in /sys/class/drm (NVIDIA, then AMD, then Intel):
  nvidia  NVML (libnvidia-ml.so.1 from the driver, via ctypes: no nvidia-smi processes): totals, encoder /
          decoder, PCIe traffic, per process (SM % samples of the last second, VRAM; compute-only processes =
          CUDA, 3D = the rest).
          NVIDIA reports no copy-engine use: the "PCIe" bar (traffic vs the link's bandwidth) stands in.
  amd     amdgpu sysfs (gpu_busy_percent, mem_busy_percent, mem_info_vram_*, hwmon temp/power/fan,
          pp_dpm_sclk) + DRM fdinfo engines (compute, dma = Copy, enc, dec) and per-process gfx % / VRAM.
  intel   i915 DRM fdinfo engines (render = 3D, compute, copy, video, video-enhance) + gt frequency;
          no VRAM on integrated GPUs; hwmon temp/power when the card has them (discrete).
  DRM fdinfo (/proc/<pid>/fdinfo of /dev/dri fds) only covers your own processes. Sampled over `dt` s.
Untested on AMD / Intel (written against the kernel's drm-usage-stats format).
"""
import ctypes
import glob
import os
import re
import time

VENDORS = {"0x10de": "nvidia", "0x1002": "amd", "0x8086": "intel"}
# PCIe MB/s per lane, one direction, by generation (after encoding); GT/s -> generation
PCIE_LANE = {1: 250, 2: 500, 3: 985, 4: 1969, 5: 3938, 6: 7563}
PCIE_GEN = {2.5: 1, 5.0: 2, 8.0: 3, 16.0: 4, 32.0: 5, 64.0: 6}


def read(path, default=None):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return default


def num(x, default=None):
    try:
        return float(re.match(r"\s*([\d.]+)", str(x)).group(1))
    except (AttributeError, ValueError, TypeError):
        return default


def card():
    """(backend, /sys/class/drm/cardN) of the GPU to show, or (None, None)."""
    found = {}
    for c in sorted(glob.glob("/sys/class/drm/card[0-9]*")):
        if not re.search(r"card\d+$", c):
            continue
        v = VENDORS.get(read(f"{c}/device/vendor", ""))
        if v and v not in found:
            found[v] = c
    for v in ("nvidia", "amd", "intel"):
        if v in found and (v != "nvidia" or nvml()):
            return v, found[v]
    return None, None


def pcie(c):
    """(gen now, gen max, lanes) from the PCI device in sysfs (any vendor)."""
    g = lambda s: PCIE_GEN.get(num(s, 0.0), 0)  # noqa: E731
    return g(read(f"{c}/device/current_link_speed")), g(read(f"{c}/device/max_link_speed")), \
        int(num(read(f"{c}/device/current_link_width"), 0))


def hwmon(c):
    return next(iter(glob.glob(f"{c}/device/hwmon/hwmon*")), None)


def bar(label, frac, value):
    return {"label": label, "frac": max(0.0, min(1.0, frac)), "value": value}


def pct(label, x):
    return bar(label, x / 100, f"{x:.0f}%")


def group(items, key):
    """[(name, {field: number})] -> one entry per name, fields added up, biggest `key` first."""
    out = {}
    for name, vals in items:
        e = out.setdefault(name, {"name": name, "count": 0, **{k: None for k in vals}})
        e["count"] += 1
        for k, v in vals.items():
            if v is not None:
                e[k] = (e[k] or 0) + v
    return sorted(out.values(), key=lambda e: -(e[key] or 0))


# ---------- DRM fdinfo (amdgpu, i915): engines busy time and memory per client ----------
UNIT = {"": 1, "B": 1, "KiB": 1024, "MiB": 2**20, "GiB": 2**30}


def fdinfo(pdev=None):
    """{client id: {"pid", "name", "engines": {engine: ns}, "capacity": {engine: n}, "vram": bytes}}."""
    out = {}
    for fd in glob.glob("/proc/[0-9]*/fd/*"):
        try:
            if not os.readlink(fd).startswith("/dev/dri/"):
                continue
            pid = fd.split("/")[2]
            info = open(fd.replace("/fd/", "/fdinfo/")).read()
        except OSError:
            continue
        kv = dict(re.findall(r"^(drm-[\w.-]+):\s*(.+)$", info, re.M))
        cid = kv.get("drm-client-id")
        if not cid or cid in out or (pdev and kv.get("drm-pdev") and kv["drm-pdev"] != pdev):
            continue
        eng, cap, vram = {}, {}, 0
        for k, v in kv.items():
            if k.startswith("drm-engine-capacity-"):
                cap[k[20:]] = int(num(v, 1))
            elif k.startswith("drm-engine-"):
                eng[k[11:]] = int(num(v, 0))
            elif k in ("drm-memory-vram", "drm-resident-local0", "drm-resident-vram0"):
                m = re.match(r"(\d+)\s*(\w*)", v)
                if m:
                    vram += int(m.group(1)) * UNIT.get(m.group(2), 1)
        out[cid] = {"pid": pid, "name": read(f"/proc/{pid}/comm", "?"), "engines": eng, "capacity": cap,
                    "vram": vram}
    return out


def fdinfo_sample(c, dt):
    """engine -> busy fraction (all your clients), and per-process [(name, {"util", "vram"})]."""
    pdev = os.path.basename(os.path.realpath(f"{c}/device"))
    a = fdinfo(pdev)
    time.sleep(dt)
    b = fdinfo(pdev)
    busy, items = {}, []
    for cid, cl in b.items():
        prev = a.get(cid, {}).get("engines", {})
        mine = {}
        for e, ns in cl["engines"].items():
            d = max(0, ns - prev.get(e, ns)) / (dt * 1e9) / max(1, cl["capacity"].get(e, 1))
            busy[e] = busy.get(e, 0) + d
            mine[e] = d
        g = max(mine.get("gfx", 0), mine.get("render", 0), mine.get("compute", 0))
        items.append((cl["name"], {"util": round(100 * g) if cl["engines"] else None,
                                   "vram": round(cl["vram"] / 2**20)}))
    return {e: min(1.0, v) for e, v in busy.items()}, items


# ---------- NVIDIA: NVML (libnvidia-ml.so.1, comes with the driver) through ctypes, no nvidia-smi forks ----------
class _Util(ctypes.Structure):
    _fields_ = [("gpu", ctypes.c_uint), ("memory", ctypes.c_uint)]


class _Mem(ctypes.Structure):
    _fields_ = [("total", ctypes.c_ulonglong), ("free", ctypes.c_ulonglong), ("used", ctypes.c_ulonglong)]


class _Proc(ctypes.Structure):          # nvmlProcessInfo_t (v2/v3 calls)
    _fields_ = [("pid", ctypes.c_uint), ("usedGpuMemory", ctypes.c_ulonglong),
                ("gpuInstanceId", ctypes.c_uint), ("computeInstanceId", ctypes.c_uint)]


class _Sample(ctypes.Structure):        # nvmlProcessUtilizationSample_t
    _fields_ = [("pid", ctypes.c_uint), ("timeStamp", ctypes.c_ulonglong), ("smUtil", ctypes.c_uint),
                ("memUtil", ctypes.c_uint), ("encUtil", ctypes.c_uint), ("decUtil", ctypes.c_uint)]


NA = 0xFFFFFFFFFFFFFFFF                 # NVML_VALUE_NOT_AVAILABLE
_nvml = None                            # (library, device handle) once loaded; False = not available


def nvml():
    """(lib, handle of GPU 0) or None. Loaded once per process (barstat keeps it)."""
    global _nvml
    if _nvml is None:
        try:
            lib = ctypes.CDLL("libnvidia-ml.so.1")
            h = ctypes.c_void_p()
            if lib.nvmlInit_v2() or lib.nvmlDeviceGetHandleByIndex_v2(0, ctypes.byref(h)):
                raise OSError("nvmlInit failed")
            _nvml = (lib, h)
        except OSError:
            _nvml = False
    return _nvml or None


def nv_uint(fn, *args):
    """value of an NVML getter with one unsigned int out-parameter, None if unsupported."""
    lib, h = nvml()
    v = ctypes.c_uint()
    return v.value if getattr(lib, fn)(h, *args, ctypes.byref(v)) == 0 else None


def nv_procs(fn):
    lib, h = nvml()
    n = ctypes.c_uint(256)
    arr = (_Proc * 256)()
    return {p.pid: p.usedGpuMemory for p in arr[:n.value]} if getattr(lib, fn)(h, ctypes.byref(n), arr) == 0 else {}


def proc_name(pid):
    """comm (cut at 15 chars by the kernel): then the program file's name from the command line if it continues it."""
    comm = read(f"/proc/{pid}/comm", "?")
    if len(comm) == 15:
        argv0 = (read(f"/proc/{pid}/cmdline", "") or "").split("\0")[0]
        base = re.split(r"[/\\]", argv0)[-1]
        if base.startswith(comm):
            return base
    return comm


def nvidia_usage():
    u = _Util()
    lib, h = nvml()
    return u.gpu if lib.nvmlDeviceGetUtilizationRates(h, ctypes.byref(u)) == 0 else None


def nvidia_info(c, dt):
    lib, h = nvml()
    name = ctypes.create_string_buffer(96)
    lib.nvmlDeviceGetName(h, name, 96)
    u, m = _Util(), _Mem()
    has_u = lib.nvmlDeviceGetUtilizationRates(h, ctypes.byref(u)) == 0
    has_m = lib.nvmlDeviceGetMemoryInfo(h, ctypes.byref(m)) == 0
    sp = ctypes.c_uint()
    v = ctypes.c_uint()
    enc = v.value if lib.nvmlDeviceGetEncoderUtilization(h, ctypes.byref(v), ctypes.byref(sp)) == 0 else None
    dec = v.value if lib.nvmlDeviceGetDecoderUtilization(h, ctypes.byref(v), ctypes.byref(sp)) == 0 else None
    # PCIe traffic, KB/s (NVML samples ~20 ms): counter 0 = TX (GPU -> host), 1 = RX
    tx, rx = nv_uint("nvmlDeviceGetPcieThroughput", 0), nv_uint("nvmlDeviceGetPcieThroughput", 1)
    # processes: VRAM from the compute / graphics lists, SM % from the utilization samples of the last ~1 s
    comp, gfx = nv_procs("nvmlDeviceGetComputeRunningProcesses_v3"), nv_procs("nvmlDeviceGetGraphicsRunningProcesses_v3")
    sm = {}
    n = ctypes.c_uint(0)
    since = ctypes.c_ulonglong(int(time.time() * 1e6) - 1_000_000)
    lib.nvmlDeviceGetProcessUtilization(h, None, ctypes.byref(n), since)      # asks for the count
    if n.value:
        arr = (_Sample * n.value)()
        if lib.nvmlDeviceGetProcessUtilization(h, arr, ctypes.byref(n), since) == 0:
            for s_ in arr[:n.value]:
                if s_.timeStamp >= since.value:
                    sm[s_.pid] = max(sm.get(s_.pid, 0), s_.smUtil)
    items, cuda = [], 0
    for pid in set(comp) | set(gfx):
        mem = [x for x in (comp.get(pid), gfx.get(pid)) if x is not None and x != NA]
        if pid in comp and pid not in gfx:              # compute only = CUDA / OpenCL work
            cuda += sm.get(pid, 0)
        items.append((proc_name(pid), {"util": sm.get(pid), "vram": round(max(mem) / 2**20) if mem else 0}))
    util = u.gpu if has_u else None
    cuda = min(cuda, util or 0)
    bars = []
    if util is not None:
        bars.append(pct("3D", util - cuda))
    if has_m and m.total:
        bars.append(bar("VRAM", m.used / m.total, f"{m.used / 2**30:.1f}/{m.total / 2**30:.0f} GiB"))
    if has_u:
        bars += [pct("Memory bus", u.memory), pct("CUDA", cuda)]
    bars += [pct(lab, x) for lab, x in (("Encode", enc), ("Decode", dec)) if x is not None]
    gen, gmax, wid = (nv_uint("nvmlDeviceGetCurrPcieLinkGeneration"), nv_uint("nvmlDeviceGetMaxPcieLinkGeneration"),
                      nv_uint("nvmlDeviceGetCurrPcieLinkWidth"))
    link = PCIE_LANE.get(gen or 0, 0) * (wid or 0)
    if rx is not None and tx is not None and link:
        bars.append(bar("PCIe", max(rx, tx) / 1000 / link, f"↓{rx / 1000:.0f} ↑{tx / 1000:.0f} MB/s"))
    stats = []
    if (t := nv_uint("nvmlDeviceGetTemperature", 0)) is not None:
        stats.append({"label": "Temperature", "value": f"{t}°C"})
    if (pw := nv_uint("nvmlDeviceGetPowerUsage")) is not None:
        pl = nv_uint("nvmlDeviceGetEnforcedPowerLimit")
        stats.append({"label": "Power", "value": f"{pw / 1000:.0f}/{pl / 1000:.0f} W" if pl else f"{pw / 1000:.0f} W"})
    if (fan := nv_uint("nvmlDeviceGetFanSpeed")) is not None:
        stats.append({"label": "Fan", "value": f"{fan}%"})
    cg, cm = nv_uint("nvmlDeviceGetClockInfo", 0), nv_uint("nvmlDeviceGetClockInfo", 2)   # graphics, memory
    # the link drops to a lower PCIe generation when idle (power saving): show the max and, if lower, now
    note = " · ".join(x for x in [f"Clock {cg} / {cm} MHz" if cg is not None and cm is not None else "",
                                  f"PCIe {gmax}.0 x{wid}" + (f" (now {gen}.0)" if gen != gmax else "") if gmax else ""] if x)
    return {"title": name.value.decode(errors="replace").replace("NVIDIA ", ""), "bars": bars, "stats": stats,
            "note": note, "procs": group(items, "vram")}


# ---------- AMD ----------
def amd_usage(c):
    v = num(read(f"{c}/device/gpu_busy_percent"))
    return None if v is None else int(v)


def amd_info(c, dt):
    d = f"{c}/device"
    busy, items = fdinfo_sample(c, dt)
    bars = []
    if (g := num(read(f"{d}/gpu_busy_percent"))) is not None:
        bars.append(pct("3D", g))
    names = {"compute": "Compute", "dma": "Copy", "enc": "Encode", "dec": "Decode"}
    for e, label in names.items():
        if e in busy:
            bars.append(pct(label, 100 * busy[e]))
    mu, mt = num(read(f"{d}/mem_info_vram_used")), num(read(f"{d}/mem_info_vram_total"))
    if mu is not None and mt:
        bars.insert(1, bar("VRAM", mu / mt, f"{mu / 2**30:.1f}/{mt / 2**30:.0f} GiB"))
    if (mb := num(read(f"{d}/mem_busy_percent"))) is not None:
        bars.append(pct("Memory bus", mb))
    stats, hw = [], hwmon(c)
    if hw:
        # junction (hottest spot) if labelled, else the first sensor (edge)
        t = None
        for lab in glob.glob(f"{hw}/temp*_label"):
            if read(lab) == "junction":
                t = num(read(lab.replace("_label", "_input")))
        t = t if t is not None else num(read(f"{hw}/temp1_input"))
        if t is not None:
            stats.append({"label": "Temperature", "value": f"{t / 1000:.0f}°C"})
        pw = num(read(f"{hw}/power1_average")) or num(read(f"{hw}/power1_input"))
        cap = num(read(f"{hw}/power1_cap"))
        if pw is not None:
            stats.append({"label": "Power", "value": f"{pw / 1e6:.0f}/{cap / 1e6:.0f} W" if cap else f"{pw / 1e6:.0f} W"})
        pwm, pmax = num(read(f"{hw}/pwm1")), num(read(f"{hw}/pwm1_max")) or 255
        if pwm is not None:
            stats.append({"label": "Fan", "value": f"{100 * pwm / pmax:.0f}%"})
    clk = next((re.search(r"(\d+)\s*Mhz", l, re.I).group(1) for l in (read(f"{d}/pp_dpm_sclk", "") or "").splitlines()
                if "*" in l and re.search(r"\d+\s*Mhz", l, re.I)), None)
    now, mx, w = pcie(c)
    note = " · ".join(x for x in [f"Clock {clk} MHz" if clk else "",
                                  f"PCIe {mx}.0 x{w}" + (f" (now {now}.0)" if now and now != mx else "") if mx else ""] if x)
    name = read(f"{d}/product_name") or "AMD GPU"
    return {"title": name, "bars": bars, "stats": stats, "note": note, "procs": group(items, "vram")}


# ---------- Intel ----------
def intel_info(c, dt):
    busy, items = fdinfo_sample(c, dt)
    names = {"render": "3D", "compute": "Compute", "copy": "Copy", "video": "Video", "video-enhance": "Video enhance"}
    bars = [pct(label, 100 * busy[e]) for e, label in names.items() if e in busy]
    stats, hw = [], hwmon(c)
    if hw:
        if (t := num(read(f"{hw}/temp1_input"))) is not None:
            stats.append({"label": "Temperature", "value": f"{t / 1000:.0f}°C"})
        if (pw := num(read(f"{hw}/power1_input"))) is not None:
            stats.append({"label": "Power", "value": f"{pw / 1e6:.0f} W"})
    act, mx = num(read(f"{c}/gt_act_freq_mhz")), num(read(f"{c}/gt_max_freq_mhz"))
    note = f"Clock {act:.0f} / {mx:.0f} MHz" if act is not None and mx else ""
    return {"title": "Intel GPU", "bars": bars, "stats": stats, "note": note, "procs": group(items, "util")}


# ---------- entry points ----------
def usage():
    """overall GPU % for the bar; None = no GPU, or Intel (needs sampling: the bar hides the item)."""
    try:
        v, c = card()
        return nvidia_usage() if v == "nvidia" else amd_usage(c) if v == "amd" else None
    except (OSError, ValueError):
        return None


def info(dt=0.5):
    v, c = card()
    if not v:
        return {"title": "GPU", "bars": [], "stats": [], "note": "No GPU found", "procs": []}
    try:
        return {"nvidia": nvidia_info, "amd": amd_info, "intel": intel_info}[v](c, dt)
    except Exception as e:  # noqa: BLE001 - show the error in the popup instead of nothing
        return {"title": "GPU", "bars": [], "stats": [], "note": f"{v}: {e}", "procs": []}
