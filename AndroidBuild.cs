using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class AndroidBuild
{
    [MenuItem("Aetheria/Build Android APK")]
    static void Build()
    {
        const string scene = "Assets/Scenes/Milestone1.unity";
        if (!File.Exists(scene))
        {
            Debug.LogError("Run Aetheria > Create Milestone 1 Scene first.");
            return;
        }
        PlayerSettings.productName = "Aetheria";
        PlayerSettings.SetApplicationIdentifier(NamedBuildTarget.Android, "com.aetheria.game");
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
        EditorUserBuildSettings.buildAppBundle = false;
        Directory.CreateDirectory("Builds");
        var report = BuildPipeline.BuildPlayer(new[] { scene }, "Builds/Aetheria.apk",
            BuildTarget.Android, BuildOptions.Development);
        if (report.summary.result == BuildResult.Succeeded) Debug.Log("APK ready: Builds/Aetheria.apk");
        else Debug.LogError("APK build failed. Check the Console.");
    }
}
