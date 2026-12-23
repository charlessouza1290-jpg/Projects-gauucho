using System.Collections.Generic;
using UnityEngine;

/// <summary>
/// Primitivas compostas + cache de materiais Standard (Built-in RP).
/// Tudo autoral/procedural: nenhum asset externo entra no spike.
/// Materiais compartilhados por cor = StaticBatchingUtility.Combine
/// consegue fundir a cidade em poucos draw calls.
/// </summary>
public static class Prim
{
    private static readonly Dictionary<string, Material> Cache = new Dictionary<string, Material>();

    public static Material Mat(Color c, float smoothness = 0.15f, float metallic = 0f)
    {
        string key = ColorUtility.ToHtmlStringRGBA(c) + smoothness + metallic;
        if (Cache.TryGetValue(key, out Material m)) return m;
        var shader = Shader.Find("Standard");
        m = new Material(shader) { color = c };
        m.SetFloat("_Glossiness", smoothness);
        m.SetFloat("_Metallic", metallic);
        Cache[key] = m;
        return m;
    }

    public static GameObject Box(Transform parent, string name, Vector3 pos, Vector3 size, Color c,
        Vector3 euler = default, bool collider = false, float smoothness = 0.15f)
    {
        var go = GameObject.CreatePrimitive(PrimitiveType.Cube);
        go.name = name;
        go.transform.SetParent(parent, false);
        go.transform.localPosition = pos;
        go.transform.localEulerAngles = euler;
        go.transform.localScale = size;
        go.GetComponent<MeshRenderer>().sharedMaterial = Mat(c, smoothness);
        if (!collider) Object.Destroy(go.GetComponent<BoxCollider>());
        return go;
    }

    public static GameObject Capsule(Transform parent, string name, Vector3 pos, float radius, float length,
        Color c, Vector3 euler = default, float smoothness = 0.2f)
    {
        // Cápsula primitiva: altura total 2, raio 0.5. Escala y = length/2 => altura = length.
        var go = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        go.name = name;
        go.transform.SetParent(parent, false);
        go.transform.localPosition = pos;
        go.transform.localEulerAngles = euler;
        go.transform.localScale = new Vector3(radius * 2f, length * 0.5f, radius * 2f);
        go.GetComponent<MeshRenderer>().sharedMaterial = Mat(c, smoothness);
        Object.Destroy(go.GetComponent<CapsuleCollider>());
        return go;
    }

    public static GameObject Sphere(Transform parent, string name, Vector3 pos, Vector3 size, Color c,
        Vector3 euler = default, float smoothness = 0.2f)
    {
        var go = GameObject.CreatePrimitive(PrimitiveType.Sphere);
        go.name = name;
        go.transform.SetParent(parent, false);
        go.transform.localPosition = pos;
        go.transform.localEulerAngles = euler;
        go.transform.localScale = size;
        go.GetComponent<MeshRenderer>().sharedMaterial = Mat(c, smoothness);
        Object.Destroy(go.GetComponent<SphereCollider>());
        return go;
    }

    public static GameObject Cylinder(Transform parent, string name, Vector3 pos, float radius, float height,
        Color c, Vector3 euler = default, bool collider = false, float smoothness = 0.2f)
    {
        var go = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
        go.name = name;
        go.transform.SetParent(parent, false);
        go.transform.localPosition = pos;
        go.transform.localEulerAngles = euler;
        go.transform.localScale = new Vector3(radius * 2f, height * 0.5f, radius * 2f);
        go.GetComponent<MeshRenderer>().sharedMaterial = Mat(c, smoothness);
        if (!collider) Object.Destroy(go.GetComponent<CapsuleCollider>());
        return go;
    }

    /// <summary>Telhado de duas águas (prisma triangular) gerado por código.</summary>
    public static GameObject Roof(Transform parent, string name, Vector3 pos, float width, float depth,
        float height, Color c, float yawDeg = 0f)
    {
        var go = new GameObject(name);
        go.transform.SetParent(parent, false);
        go.transform.localPosition = pos;
        go.transform.localEulerAngles = new Vector3(0f, yawDeg, 0f);

        float hw = width * 0.5f, hd = depth * 0.5f;
        // Cumeeira ao longo de X; águas descem para +Z e -Z.
        Vector3[] v =
        {
            new Vector3(-hw, 0f, -hd), new Vector3(hw, 0f, -hd),   // 0,1 beiral fundo
            new Vector3(-hw, 0f,  hd), new Vector3(hw, 0f,  hd),   // 2,3 beiral frente
            new Vector3(-hw, height, 0f), new Vector3(hw, height, 0f) // 4,5 cumeeira
        };
        int[] tris =
        {
            2, 3, 5, 2, 5, 4,   // água da frente
            1, 0, 4, 1, 4, 5,   // água do fundo
            0, 2, 4,            // empena esquerda
            3, 1, 5,            // empena direita
            0, 1, 3, 0, 3, 2    // base (fecha o sólido)
        };
        var mesh = new Mesh { name = "RoofPrism" };
        mesh.vertices = v;
        mesh.triangles = tris;
        mesh.RecalculateNormals();
        mesh.RecalculateBounds();
        go.AddComponent<MeshFilter>().sharedMesh = mesh;
        go.AddComponent<MeshRenderer>().sharedMaterial = Mat(c, 0.1f);
        return go;
    }

    public static TextMesh Sign(Transform parent, string name, Vector3 pos, string text,
        Color color, float size = 0.55f, float yawDeg = 0f)
    {
        var go = new GameObject(name);
        go.transform.SetParent(parent, false);
        go.transform.localPosition = pos;
        go.transform.localEulerAngles = new Vector3(0f, yawDeg, 0f);
        var tm = go.AddComponent<TextMesh>();
        tm.text = text;
        tm.fontSize = 64;
        tm.characterSize = size * 0.1f;
        tm.anchor = TextAnchor.MiddleCenter;
        tm.alignment = TextAlignment.Center;
        tm.color = color;
        return tm;
    }

    public static void Wire(Transform parent, string name, Vector3 a, Vector3 b, float sag = 0.55f)
    {
        var go = new GameObject(name);
        go.transform.SetParent(parent, false);
        var lr = go.AddComponent<LineRenderer>();
        lr.material = Mat(new Color(0.08f, 0.08f, 0.09f));
        lr.widthMultiplier = 0.025f;
        const int n = 9;
        lr.positionCount = n;
        for (int i = 0; i < n; i++)
        {
            float t = i / (float)(n - 1);
            Vector3 p = Vector3.Lerp(a, b, t);
            p.y -= Mathf.Sin(t * Mathf.PI) * sag;
            lr.SetPosition(i, p);
        }
        lr.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
    }
}
