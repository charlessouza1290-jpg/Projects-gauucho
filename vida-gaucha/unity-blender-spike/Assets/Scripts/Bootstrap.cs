using UnityEngine;

/// <summary>
/// Ponto de entrada do spike: a cena Setor1.unity só tem câmera +
/// este objeto; o mundo inteiro nasce aqui em runtime (procedural).
/// Teclas: WASD andar, Shift correr, Space pular, C agachar,
/// T trocar Charles/Rafaela, V 1ª/3ª pessoa, F1/F2/F3 presets,
/// clique captura o mouse, Esc solta.
/// </summary>
public class Bootstrap : MonoBehaviour
{
    PlayerController charles, rafaela, active;
    CameraRig camRig;
    Camera cam;
    Light sun;
    int preset = 1; // 0 Eco, 1 Equilibrado, 2 Visual
    float fpsSmooth = 30f;
    string presetName = "Equilibrado";

    void Awake()
    {
        Application.targetFrameRate = 30;
        QualitySettings.vSyncCount = 0;

        WorldBuilder.Build();
        SetupSunAndSky();
        SetupCamera();

        charles = SpawnCharacter("Charles", 1.78f, false,
            skin: new Color(0.80f, 0.60f, 0.45f), hair: new Color(0.16f, 0.12f, 0.09f),
            shirt: new Color(0.16f, 0.45f, 0.50f), pants: new Color(0.22f, 0.30f, 0.48f),
            shoes: new Color(0.90f, 0.90f, 0.88f),
            pos: WorldBuilder.SpawnPoint, yaw: 0f); // frente +Z, p/ Dorival
        rafaela = SpawnCharacter("Rafaela", 1.66f, true,
            skin: new Color(0.86f, 0.66f, 0.52f), hair: new Color(0.20f, 0.13f, 0.09f),
            shirt: new Color(0.85f, 0.38f, 0.32f), pants: new Color(0.20f, 0.20f, 0.26f),
            shoes: new Color(0.95f, 0.85f, 0.80f),
            pos: WorldBuilder.SpawnPoint + new Vector3(0f, 0f, -1.6f), yaw: 0f);

        SetActive(charles);
        ApplyPreset(1);
        Cursor.lockState = CursorLockMode.Locked;
        Cursor.visible = false;
    }

    PlayerController SpawnCharacter(string name, float height, bool female,
        Color skin, Color hair, Color shirt, Color pants, Color shoes,
        Vector3 pos, float yaw)
    {
        var rig = CharacterRig.Build(name, height, female, skin, hair, shirt, pants, shoes);
        rig.gameObject.AddComponent<CharacterController>();
        rig.gameObject.AddComponent<ProceduralAnimator>();
        var pc = rig.gameObject.AddComponent<PlayerController>();
        pc.Teleport(pos, yaw);
        return pc;
    }

    void SetupSunAndSky()
    {
        var sunGo = new GameObject("Sol");
        sun = sunGo.AddComponent<Light>();
        sun.type = LightType.Directional;
        sun.color = new Color(1f, 0.92f, 0.80f);
        sun.intensity = 1.1f;
        sunGo.transform.rotation = Quaternion.Euler(48f, -35f, 0f);
        RenderSettings.ambientLight = new Color(0.55f, 0.62f, 0.72f);
        RenderSettings.fog = true;
        RenderSettings.fogColor = new Color(0.74f, 0.82f, 0.90f);
        RenderSettings.fogMode = FogMode.Linear;
    }

    void SetupCamera()
    {
        cam = Camera.main;
        if (cam == null)
        {
            var go = new GameObject("Main Camera") { tag = "MainCamera" };
            cam = go.AddComponent<Camera>();
            go.AddComponent<AudioListener>();
        }
        cam.backgroundColor = new Color(0.62f, 0.78f, 0.92f);
        cam.clearFlags = CameraClearFlags.SolidColor;
        cam.nearClipPlane = 0.08f;
        camRig = cam.gameObject.AddComponent<CameraRig>();
    }

    void SetActive(PlayerController pc)
    {
        active = pc;
        charles.IsActive = pc == charles;
        rafaela.IsActive = pc == rafaela;
        camRig.SetTarget(pc);
    }

    void Update()
    {
        float dt = Time.deltaTime;
        fpsSmooth = Mathf.Lerp(fpsSmooth, 1f / Mathf.Max(dt, 0.0001f), dt * 3f);

        if (Input.GetKeyDown(KeyCode.T))
            SetActive(active == charles ? rafaela : charles);
        if (Input.GetKeyDown(KeyCode.V)) camRig.ToggleFirstPerson();
        if (Input.GetKeyDown(KeyCode.F1)) ApplyPreset(0);
        if (Input.GetKeyDown(KeyCode.F2)) ApplyPreset(1);
        if (Input.GetKeyDown(KeyCode.F3)) ApplyPreset(2);
        if (Input.GetMouseButtonDown(0) && Cursor.lockState != CursorLockMode.Locked)
        {
            Cursor.lockState = CursorLockMode.Locked;
            Cursor.visible = false;
        }
        if (Input.GetKeyDown(KeyCode.Escape))
        {
            Cursor.lockState = CursorLockMode.None;
            Cursor.visible = true;
        }

        var companion = active == charles ? rafaela : charles;
        active.TickActive(cam.transform, dt);
        companion.TickCompanion(active, dt);
    }

    /// <summary>Presets combinados com o Godot p/ comparação justa (30 fps).</summary>
    void ApplyPreset(int p)
    {
        preset = p;
        switch (p)
        {
            case 0: // Eco 720p, sem sombra, 70 m
                presetName = "Eco";
                SetRes(1280, 720);
                sun.shadows = LightShadows.None;
                cam.farClipPlane = 70f;
                RenderSettings.fogStartDistance = 45f;
                RenderSettings.fogEndDistance = 70f;
                break;
            case 1: // Equilibrado 900p, sombra 512, 100 m
                presetName = "Equilibrado";
                SetRes(1600, 900);
                sun.shadows = LightShadows.Hard;
                sun.shadowCustomResolution = 512;
                QualitySettings.shadowDistance = 55f;
                cam.farClipPlane = 100f;
                RenderSettings.fogStartDistance = 65f;
                RenderSettings.fogEndDistance = 100f;
                break;
            default: // Visual 1080p, sombra 1024, 120 m
                presetName = "Visual";
                SetRes(1920, 1080);
                sun.shadows = LightShadows.Soft;
                sun.shadowCustomResolution = 1024;
                QualitySettings.shadowDistance = 75f;
                cam.farClipPlane = 120f;
                RenderSettings.fogStartDistance = 85f;
                RenderSettings.fogEndDistance = 120f;
                break;
        }
    }

    static void SetRes(int w, int h)
    {
        if (!Application.isEditor)
            Screen.SetResolution(w, h, FullScreenMode.Windowed);
    }

    void OnGUI()
    {
        var style = new GUIStyle(GUI.skin.label)
        {
            fontSize = 15,
            normal = { textColor = Color.white }
        };
        string who = active == charles ? "Charles" : "Rafaela";
        string camMode = camRig.FirstPerson ? "1ª pessoa" : "3ª pessoa";
        float ms = 1000f / Mathf.Max(fpsSmooth, 1f);
        string text =
            $"VIDA GAÚCHA — SPIKE UNITY (Setor 1: Rua Esperança x Dorival)\n" +
            $"Jogando com: {who}  |  Câmera: {camMode}  |  Preset: {presetName} (F1/F2/F3)\n" +
            $"{fpsSmooth:0} fps  ({ms:0.0} ms)\n" +
            "WASD andar · Shift correr · Space pular · C agachar · T trocar · V câmera · Esc soltar mouse";
        GUI.Box(new Rect(12, 12, 560, 92), GUIContent.none);
        GUI.Label(new Rect(22, 18, 545, 84), text, style);
    }
}
