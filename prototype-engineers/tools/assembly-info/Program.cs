using System.Diagnostics;
using System.Reflection;

if (args.Length != 2 || !File.Exists(args[1]))
{
    Console.Error.WriteLine("usage: assembly-info <file-version|assembly-version> <assembly.dll>");
    return 2;
}
var version = args[0] switch
{
    "file-version" => FileVersionInfo.GetVersionInfo(args[1]).FileVersion,
    "assembly-version" => AssemblyName.GetAssemblyName(args[1]).Version?.ToString(),
    _ => null
};
if (string.IsNullOrWhiteSpace(version)) return 1;
Console.WriteLine(version);
