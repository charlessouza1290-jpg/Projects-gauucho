using UnityEngine;

/// <summary>
/// Corpo articulado procedural em proporção adulta natural (~7,4 cabeças).
/// Nada de bloco: cápsulas/esferas compostas, ombro-cotovelo-pulso e
/// quadril-joelho-tornozelo como juntas reais para a animação procedural.
/// Charles 1,78 m / Rafaela 1,66 m (parâmetro height escala o esqueleto).
/// </summary>
public class CharacterRig : MonoBehaviour
{
    public string DisplayName;
    public float Height = 1.78f;
    public bool Female;

    // Juntas animadas pelo ProceduralAnimator
    public Transform Visual, Hips, Spine, Chest, Neck, Head;
    public Transform ShoulderL, ElbowL, ShoulderR, ElbowR;
    public Transform HipL, KneeL, AnkleL, HipR, KneeR, AnkleR;
    public Renderer[] HeadRenderers;

    public float HipHeight => Height * 0.53f;   // ~0,94 m no Charles
    public float LegLength => Height * 0.485f;  // coxa + canela

    public static CharacterRig Build(string name, float height, bool female,
        Color skin, Color hair, Color shirt, Color pants, Color shoes)
    {
        var root = new GameObject(name);
        var rig = root.AddComponent<CharacterRig>();
        rig.DisplayName = name;
        rig.Height = height;
        rig.Female = female;
        float s = height / 1.78f;               // escala vs. Charles
        float shoulderW = (female ? 0.40f : 0.46f) * s;
        float hipW = (female ? 0.20f : 0.18f) * s;

        rig.Visual = Joint(root.transform, "Visual", Vector3.zero);
        rig.Hips = Joint(rig.Visual, "Hips", new Vector3(0f, rig.HipHeight, 0f));
        // Pelve / quadril (calça)
        Prim.Sphere(rig.Hips, "Pelve", new Vector3(0f, 0.01f, 0f),
            new Vector3(hipW * 2f + 0.06f, 0.24f * s, 0.24f * s), pants);
        Prim.Capsule(rig.Hips, "Cintura", new Vector3(0f, 0.10f * s, 0f),
            0.145f * s, 0.22f * s, shirt);

        rig.Spine = Joint(rig.Hips, "Spine", new Vector3(0f, 0.16f * s, 0f));
        rig.Chest = Joint(rig.Spine, "Chest", new Vector3(0f, 0.20f * s, 0f));
        // Peito: cápsula achatada (largura de ombros, profundidade menor)
        var chestMesh = Prim.Capsule(rig.Chest, "Peito", new Vector3(0f, 0.10f * s, 0f),
            0.16f * s, 0.42f * s, shirt);
        chestMesh.transform.localScale = new Vector3(shoulderW, 0.21f * s, 0.27f * s);
        Prim.Capsule(rig.Spine, "Abdomen", new Vector3(0f, 0.06f * s, 0f),
            0.14f * s, 0.30f * s, shirt);

        rig.Neck = Joint(rig.Chest, "Neck", new Vector3(0f, 0.30f * s, 0f));
        Prim.Cylinder(rig.Neck, "Pescoco", new Vector3(0f, 0.03f * s, 0f),
            0.05f * s, 0.12f * s, skin);
        rig.Head = Joint(rig.Neck, "Head", new Vector3(0f, 0.10f * s, 0f));
        BuildHead(rig, s, skin, hair, shirt);

        rig.ShoulderL = BuildArm(rig, -1f, s, shoulderW, skin, shirt, out rig.ElbowL);
        rig.ShoulderR = BuildArm(rig, +1f, s, shoulderW, skin, shirt, out rig.ElbowR);
        rig.HipL = BuildLeg(rig, -1f, s, hipW, pants, shoes, out rig.KneeL, out rig.AnkleL);
        rig.HipR = BuildLeg(rig, +1f, s, hipW, pants, shoes, out rig.KneeR, out rig.AnkleR);
        return rig;
    }

    static Transform Joint(Transform parent, string name, Vector3 pos)
    {
        var go = new GameObject(name);
        go.transform.SetParent(parent, false);
        go.transform.localPosition = pos;
        return go.transform;
    }

    static void BuildHead(CharacterRig rig, float s, Color skin, Color hair, Color shirt)
    {
        var head = rig.Head;
        // Crânio oval (altura 0,24 m no Charles => 1,78/0,24 ≈ 7,4 cabeças)
        Prim.Sphere(head, "Cranio", new Vector3(0f, 0.10f * s, 0f),
            new Vector3(0.195f, 0.24f, 0.215f) * s, skin, smoothness: 0.35f);
        // Mandíbula/queixo suave
        Prim.Sphere(head, "Queixo", new Vector3(0f, 0.005f * s, 0.035f * s),
            new Vector3(0.145f, 0.13f, 0.16f) * s, skin, smoothness: 0.35f);
        // Nariz e olhos discretos (estilizado maduro, sem cara de boneco)
        Prim.Sphere(head, "Nariz", new Vector3(0f, 0.075f * s, 0.105f * s),
            new Vector3(0.035f, 0.05f, 0.04f) * s, skin);
        var eye = new Color(0.12f, 0.09f, 0.08f);
        foreach (float sx in new[] { -1f, 1f })
        {
            Prim.Sphere(head, "Olho", new Vector3(sx * 0.038f * s, 0.115f * s, 0.098f * s),
                new Vector3(0.028f, 0.032f, 0.02f) * s, eye, smoothness: 0.7f);
            Prim.Sphere(head, "Orelha", new Vector3(sx * 0.098f * s, 0.09f * s, 0f),
                new Vector3(0.025f, 0.055f, 0.04f) * s, skin);
        }
        // Cabelo: esfera deslocada para trás/cima, rosto livre na frente
        Prim.Sphere(head, "Cabelo", new Vector3(0f, 0.135f * s, -0.038f * s),
            new Vector3(0.21f, 0.25f, 0.23f) * s, hair, smoothness: 0.45f);
        if (rig.Female)
        {
            // Cabelo longo caindo pelas costas até o meio das costas
            var back = Prim.Capsule(head, "CabeloLongo", new Vector3(0f, -0.22f * s, -0.115f * s),
                0.105f * s, 0.62f * s, hair, smoothness: 0.45f);
            back.transform.localScale = new Vector3(0.23f * s, 0.31f * s, 0.11f * s);
            foreach (float sx in new[] { -1f, 1f })
                Prim.Capsule(head, "Mecha", new Vector3(sx * 0.105f * s, -0.10f * s, -0.03f * s),
                    0.038f * s, 0.42f * s, hair, smoothness: 0.45f);
        }
        else
        {
            // Barba curta do Charles (sombra de mandíbula)
            Prim.Sphere(head, "Barba", new Vector3(0f, -0.025f * s, 0.038f * s),
                new Vector3(0.14f, 0.10f, 0.15f) * s,
                new Color(hair.r, hair.g, hair.b, 1f), smoothness: 0.5f);
        }
        rig.HeadRenderers = head.GetComponentsInChildren<Renderer>();
    }

    static Transform BuildArm(CharacterRig rig, float side, float s, float shoulderW,
        Color skin, Color shirt, out Transform elbow)
    {
        var shoulder = Joint(rig.Chest, side < 0 ? "ShoulderL" : "ShoulderR",
            new Vector3(side * shoulderW * 0.5f, 0.24f * s, 0f));
        // Ombro arredondado + braço (manga curta: metade camisa, metade pele)
        Prim.Sphere(shoulder, "Ombro", Vector3.zero,
            new Vector3(0.135f, 0.15f, 0.14f) * s, shirt);
        float upperLen = 0.30f * s, foreLen = 0.27f * s;
        Prim.Capsule(shoulder, "BracoManga", new Vector3(0f, -upperLen * 0.28f, 0f),
            0.058f * s, upperLen * 0.62f, shirt);
        Prim.Capsule(shoulder, "Braco", new Vector3(0f, -upperLen * 0.72f, 0f),
            0.048f * s, upperLen * 0.62f, skin);
        elbow = Joint(shoulder, side < 0 ? "ElbowL" : "ElbowR",
            new Vector3(0f, -upperLen, 0f));
        Prim.Capsule(elbow, "Antebraco", new Vector3(0f, -foreLen * 0.5f, 0f),
            0.042f * s, foreLen, skin);
        // Mão simples achatada
        Prim.Sphere(elbow, "Mao", new Vector3(0f, -foreLen - 0.045f * s, 0.01f * s),
            new Vector3(0.075f, 0.13f, 0.045f) * s, skin);
        return shoulder;
    }

    static Transform BuildLeg(CharacterRig rig, float side, float s, float hipW,
        Color pants, Color shoes, out Transform knee, out Transform ankle)
    {
        var hip = Joint(rig.Hips, side < 0 ? "HipL" : "HipR",
            new Vector3(side * hipW * 0.55f, -0.03f * s, 0f));
        float thighLen = 0.44f * s, shinLen = 0.42f * s;
        Prim.Capsule(hip, "Coxa", new Vector3(0f, -thighLen * 0.5f, 0f),
            0.082f * s, thighLen, pants);
        knee = Joint(hip, side < 0 ? "KneeL" : "KneeR",
            new Vector3(0f, -thighLen, 0f));
        Prim.Sphere(knee, "Joelho", Vector3.zero,
            new Vector3(0.115f, 0.13f, 0.12f) * s, pants);
        Prim.Capsule(knee, "Canela", new Vector3(0f, -shinLen * 0.5f, 0f),
            0.058f * s, shinLen, pants);
        ankle = Joint(knee, side < 0 ? "AnkleL" : "AnkleR",
            new Vector3(0f, -shinLen, 0f));
        // Tênis: caixa arredondada por esfera achatada + sola
        Prim.Sphere(ankle, "Tenis", new Vector3(0f, -0.045f * s, 0.055f * s),
            new Vector3(0.105f, 0.085f, 0.27f) * s, shoes);
        Prim.Box(ankle, "Sola", new Vector3(0f, -0.082f * s, 0.055f * s),
            new Vector3(0.11f, 0.03f, 0.28f) * s, new Color(0.92f, 0.92f, 0.90f));
        return hip;
    }
}
