param(
  [Parameter(Mandatory)] [string] $Executable,
  [Parameter(Mandatory)] [string[]] $Arguments,
  [int] $MemoryGiB = 12,
  [int] $CpuPercent = 30
)

$source = @'
using System;
using System.Runtime.InteropServices;
public static class VeylJob {
  [StructLayout(LayoutKind.Sequential)] public struct BasicLimits {
    public long PerProcessUserTimeLimit, PerJobUserTimeLimit;
    public uint LimitFlags;
    public UIntPtr MinimumWorkingSetSize, MaximumWorkingSetSize;
    public uint ActiveProcessLimit;
    public UIntPtr Affinity;
    public uint PriorityClass, SchedulingClass;
  }
  [StructLayout(LayoutKind.Sequential)] public struct IoCounters {
    public ulong ReadOperationCount, WriteOperationCount, OtherOperationCount;
    public ulong ReadTransferCount, WriteTransferCount, OtherTransferCount;
  }
  [StructLayout(LayoutKind.Sequential)] public struct ExtendedLimits {
    public BasicLimits BasicLimitInformation;
    public IoCounters IoInfo;
    public UIntPtr ProcessMemoryLimit, JobMemoryLimit, PeakProcessMemoryUsed, PeakJobMemoryUsed;
  }
  [StructLayout(LayoutKind.Sequential)] public struct CpuLimits {
    public uint ControlFlags, CpuRate;
  }
  [DllImport("kernel32.dll", SetLastError=true)] public static extern IntPtr CreateJobObject(IntPtr attributes, string name);
  [DllImport("kernel32.dll", SetLastError=true)] public static extern bool SetInformationJobObject(IntPtr job, int infoClass, ref ExtendedLimits info, uint length);
  [DllImport("kernel32.dll", SetLastError=true)] public static extern bool SetInformationJobObject(IntPtr job, int infoClass, ref CpuLimits info, uint length);
  [DllImport("kernel32.dll", SetLastError=true)] public static extern bool AssignProcessToJobObject(IntPtr job, IntPtr process);
  [DllImport("kernel32.dll")] public static extern bool CloseHandle(IntPtr handle);
}
'@
Add-Type -TypeDefinition $source -ErrorAction Stop
$job = [VeylJob]::CreateJobObject([IntPtr]::Zero, $null)
if ($job -eq [IntPtr]::Zero) { throw 'CreateJobObject failed' }
try {
  $limits = [VeylJob+ExtendedLimits]::new()
  $limits.BasicLimitInformation.LimitFlags = 0x2000
  $limits.JobMemoryLimit = [UIntPtr]::new([uint64]$MemoryGiB * 1GB)
  $size = [Runtime.InteropServices.Marshal]::SizeOf([type][VeylJob+ExtendedLimits])
  if (-not [VeylJob]::SetInformationJobObject($job, 9, [ref]$limits, [uint32]$size)) { throw "Memory cap failed: $([Runtime.InteropServices.Marshal]::GetLastWin32Error())" }
  $cpu = [VeylJob+CpuLimits]::new()
  $cpu.ControlFlags = 0x5
  $cpu.CpuRate = [uint32]($CpuPercent * 100)
  if (-not [VeylJob]::SetInformationJobObject($job, 15, [ref]$cpu, 8)) { throw "CPU cap failed: $([Runtime.InteropServices.Marshal]::GetLastWin32Error())" }
  $process = Start-Process -FilePath $Executable -ArgumentList $Arguments -PassThru -NoNewWindow
  if (-not [VeylJob]::AssignProcessToJobObject($job, $process.Handle)) {
    Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue
    throw "Job assignment failed: $([Runtime.InteropServices.Marshal]::GetLastWin32Error())"
  }
  Write-Host "Build PID $($process.Id): ${MemoryGiB} GiB job memory, ${CpuPercent}% CPU hard cap"
  $process.WaitForExit()
  exit $process.ExitCode
} finally {
  [VeylJob]::CloseHandle($job) | Out-Null
}
