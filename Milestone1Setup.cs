using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;

public static class Milestone1Setup
{
    [MenuItem("Aetheria/Create Milestone 1 Scene")]
    static void Create()
    {
        if (!EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
        EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects);
        if (!AssetDatabase.IsValidFolder("Assets/Scenes")) AssetDatabase.CreateFolder("Assets", "Scenes");

        const int res = 257;
        var data = new TerrainData { heightmapResolution = res };
        data.size = new Vector3(300, 30, 300);
        var heights = new float[res, res];
        for (int z = 0; z < res; z++)
            for (int x = 0; x < res; x++)
            {
                float d = Vector2.Distance(new Vector2(x, z), Vector2.one * (res / 2));
                float hills = Mathf.PerlinNoise(x * 0.025f, z * 0.025f) * 0.6f;
                heights[z, x] = Mathf.Lerp(0.1f, hills, Mathf.InverseLerp(20, 60, d));
            }
        data.SetHeights(0, 0, heights);
        AssetDatabase.CreateAsset(data, AssetDatabase.GenerateUniqueAssetPath("Assets/Scenes/M1Terrain.asset"));
        var terrain = Terrain.CreateTerrainGameObject(data);
        terrain.transform.position = new Vector3(-150, -3, -150);

        // Temporary stand-in until a humanoid model is imported.
        var player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        player.name = "Player";
        Object.DestroyImmediate(player.GetComponent<CapsuleCollider>());
        player.transform.position = new Vector3(0, 1.5f, 0);
        var controller = player.AddComponent<PlayerController>();
        var nose = GameObject.CreatePrimitive(PrimitiveType.Cube);
        Object.DestroyImmediate(nose.GetComponent<BoxCollider>());
        nose.transform.SetParent(player.transform, false);
        nose.transform.localPosition = new Vector3(0, 0.5f, 0.5f);
        nose.transform.localScale = new Vector3(0.5f, 0.15f, 0.2f);

        var camera = Camera.main;
        camera.gameObject.AddComponent<ThirdPersonCamera>().target = player.transform;
        controller.cameraTransform = camera.transform;

        EditorSceneManager.SaveScene(UnityEngine.SceneManagement.SceneManager.GetActiveScene(),
            AssetDatabase.GenerateUniqueAssetPath("Assets/Scenes/Milestone1.unity"));
    }
}
