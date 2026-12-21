using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.SceneManagement;

namespace ZombieExpress.EditorTools
{
    /// <summary>
    /// One-time project setup: creates the Main scene (a single GameBoot object builds
    /// the whole game at runtime), registers it in Build Settings, makes sure the custom
    /// particle shaders ship in builds and applies Android player settings.
    /// Runs automatically the first time the project is opened; also on the menu.
    /// </summary>
    [InitializeOnLoad]
    public static class ZESetup
    {
        const string ScenePath = "Assets/ZombieExpress/Scenes/Main.unity";
        const string DoneKey = "ZE_SetupDone_v3";

        static ZESetup()
        {
            EditorApplication.delayCall += () =>
            {
                if (EditorApplication.isPlayingOrWillChangePlaymode) return;
                if (!File.Exists(ScenePath) || !EditorPrefs.GetBool(DoneKey, false)) Setup(false);
            };
        }

        [MenuItem("Zombie Express/Setup Project", priority = 0)]
        public static void SetupMenu() => Setup(true);

        [MenuItem("Zombie Express/Open Main Scene", priority = 1)]
        public static void OpenMain()
        {
            if (File.Exists(ScenePath)) EditorSceneManager.OpenScene(ScenePath);
        }

        [MenuItem("Zombie Express/Delete Save File", priority = 20)]
        public static void DeleteSave()
        {
            string p = Path.Combine(Application.persistentDataPath, "ze_save.json");
            if (File.Exists(p)) File.Delete(p);
            if (File.Exists(p + ".bak")) File.Delete(p + ".bak");
            Debug.Log("[ZombieExpress] Save deleted: " + p);
        }

        // Batch-mode entry: Unity -batchmode -projectPath . -executeMethod ZombieExpress.EditorTools.ZESetup.BatchSetup -quit
        public static void BatchSetup() => Setup(false);

        static void Setup(bool interactive)
        {
            Directory.CreateDirectory("Assets/ZombieExpress/Scenes");
            if (!File.Exists(ScenePath))
            {
                var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
                var boot = new GameObject("GameBoot");
                boot.AddComponent<GameBoot>();
                EditorSceneManager.SaveScene(scene, ScenePath);
            }
            else if (interactive)
            {
                EditorSceneManager.OpenScene(ScenePath);
            }

            var scenes = new List<EditorBuildSettingsScene>(EditorBuildSettings.scenes);
            if (!scenes.Exists(s => s.path == ScenePath))
            {
                scenes.Insert(0, new EditorBuildSettingsScene(ScenePath, true));
                EditorBuildSettings.scenes = scenes.ToArray();
            }

            IncludeShaders("ZE/ParticleAdditive", "ZE/ParticleAlpha", "ZE/Foliage", "Universal Render Pipeline/Lit",
                           "Universal Render Pipeline/Unlit", "Universal Render Pipeline/Terrain/Lit");
            EnsureTerrainMaterial();

            PlayerSettings.productName = "Zombie Express: Last Train Out";
            PlayerSettings.companyName = "ZombieExpress";
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.AutoRotation;
            PlayerSettings.allowedAutorotateToPortrait = false;
            PlayerSettings.allowedAutorotateToPortraitUpsideDown = false;
            PlayerSettings.allowedAutorotateToLandscapeLeft = true;
            PlayerSettings.allowedAutorotateToLandscapeRight = true;
            PlayerSettings.SetScriptingBackend(UnityEditor.Build.NamedBuildTarget.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;

            EditorPrefs.SetBool(DoneKey, true);
            AssetDatabase.SaveAssets();
            if (SceneManager.GetActiveScene().path != ScenePath && File.Exists(ScenePath) &&
                !SceneManager.GetActiveScene().isDirty)
                EditorSceneManager.OpenScene(ScenePath);
            Debug.Log("[ZombieExpress] Project setup complete. Open " + ScenePath + " and press Play.");
        }

        /// <summary>The runtime-built terrain uses this as its material template (StationBuilder.BuildTerrain).</summary>
        static void EnsureTerrainMaterial()
        {
            const string dir = "Assets/ZombieExpress/Resources/Materials";
            const string path = dir + "/TerrainLit.mat";
            if (File.Exists(path)) return;
            var sh = Shader.Find("Universal Render Pipeline/Terrain/Lit");
            if (sh == null) { Debug.LogWarning("[ZombieExpress] URP Terrain/Lit shader not found"); return; }
            Directory.CreateDirectory(dir);
            var m = new Material(sh) { name = "TerrainLit", enableInstancing = true };
            AssetDatabase.CreateAsset(m, path);
        }

        static void IncludeShaders(params string[] names)
        {
            var gs = AssetDatabase.LoadAssetAtPath<Object>("ProjectSettings/GraphicsSettings.asset");
            if (gs == null) return;
            var so = new SerializedObject(gs);
            var arr = so.FindProperty("m_AlwaysIncludedShaders");
            if (arr == null) return;
            foreach (var n in names)
            {
                var sh = Shader.Find(n);
                if (sh == null) continue;
                bool found = false;
                for (int i = 0; i < arr.arraySize; i++)
                    if (arr.GetArrayElementAtIndex(i).objectReferenceValue == sh) { found = true; break; }
                if (found) continue;
                arr.InsertArrayElementAtIndex(arr.arraySize);
                arr.GetArrayElementAtIndex(arr.arraySize - 1).objectReferenceValue = sh;
            }
            so.ApplyModifiedProperties();
        }
    }
}
