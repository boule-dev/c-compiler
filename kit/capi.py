import os, pathlib, sys
R, F = pathlib.Path("/tmp/ril"), pathlib.Path("/kit/files")
for a, b in (("artifacts/musl-sysroot/aarch64", "musl"), ("src/Rilica.LinuxSyscalls/bin/Release/net10.0", "rilica"), ("src/Rilica.Cli/bin/Release/net10.0", "rilica")):
    (R / a).parent.mkdir(parents=True, exist_ok=True); (R / a).symlink_to(F / b)
os.environ.update(RILICA=str(R), DOTNET_ROLL_FORWARD="LatestMajor")
sys.path.insert(0, "/boule/test/capi/extension"); sys.argv = ["run.py"]
import run
run.BUILT = pathlib.Path("/boule/artifacts/dist-musl-arm64"); run.main()
