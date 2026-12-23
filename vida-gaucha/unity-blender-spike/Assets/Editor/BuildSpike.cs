using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEngine;

/// <summary>
/// Build Windows 64 portátil (Mono) do spike.
/// Menu: Vida Gaúcha > Build Windows 64 (portátil)
/// Batch: Unity -batchmode -quit -projectPath . -buildTarget StandaloneWindows64
///        -executeMethod BuildSpike.BuildWindows64Batch
/// Saída: Builds/VidaGaucha-Unity/VidaGaucha-Unity.exe (zipar a pasta).
/// </summary>
public static class BuildSpike
{
    const string ScenePath = "Assets/Scenes/Setor1.unity";
    const string OutputDir = "Builds/VidaGaucha-Unity";
    const string OutputExe = OutputDir + "/VidaGaucha-Unity.exe";

    [MenuItem("Vida Gaúcha/Build Windows 64 (portátil)")]
    public static void BuildWindows64Menu()
    {
        if (Build())
            EditorUtility.RevealInFinder(OutputExe);
    }

    public static void BuildWindows64Batch()
    {
        if (!Build())
            EditorApplication.Exit(1);
    }

    static bool Build()
    {
        Directory.CreateDirectory(OutputDir);
        PlayerSettings.companyName = "Vida Gaucha (projeto do usuario)";
        PlayerSettings.productName = "Vida Gaucha - Spike Unity";
        PlayerSettings.SetScriptingBackend(
            NamedBuildTarget.Standalone, ScriptingImplementation.Mono2x);
        PlayerSettings.SetManagedStrippingLevel(
            NamedBuildTarget.Standalone, ManagedStrippingLevel.Minimal);
        PlayerSettings.defaultScreenWidth = 1600;
        PlayerSettings.defaultScreenHeight = 900;
        PlayerSettings.fullScreenMode = FullScreenMode.Windowed;

        var options = new BuildPlayerOptions
        {
            scenes = new[] { ScenePath },
            locationPathName = OutputExe,
            target = BuildTarget.StandaloneWindows64,
            options = BuildOptions.None,
        };
        BuildReport report = BuildPipeline.BuildPlayer(options);
        var s = report.summary;
        Debug.Log($"[Spike] Build {s.result}: {s.outputPath} " +
                  $"({s.totalSize / (1024 * 1024)} MB, {s.totalErrors} erros, " +
                  $"{s.totalTime.TotalSeconds:0}s)");
        return s.result == BuildResult.Succeeded;
    }
}
