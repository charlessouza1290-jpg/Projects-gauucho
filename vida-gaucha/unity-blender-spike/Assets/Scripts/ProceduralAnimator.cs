using UnityEngine;

/// <summary>
/// Animação 100% procedural (sem clipes externos): a fase da marcha é
/// amarrada à velocidade real e ao comprimento da passada, então o pé
/// de apoio não desliza ("sem muletas"). Parâmetros de ajuste fino estão
/// agrupados abaixo — mexa neles vendo o personagem de lado.
/// Convenção: membro apontando para -Y; rotation.x negativo = balança
/// para frente (+Z local); joelho/cotovelo dobram com rotation.x positivo
/// (joelho) e negativo (cotovelo, antebraço sobe para frente).
/// </summary>
public class ProceduralAnimator : MonoBehaviour
{
    // ---- ajuste fino da marcha ----
    public float WalkStep = 0.72f;      // comprimento do passo andando (m, Charles)
    public float RunStep = 1.18f;       // passo correndo
    public float ArmSwingWalk = 0.55f;  // rad de balanço do braço andando
    public float ArmSwingRun = 0.85f;
    public float KneeBendWalk = 0.95f;  // rad máx. de flexão do joelho no balanço
    public float KneeBendRun = 1.65f;
    public float BobWalk = 0.035f;      // sobe-e-desce do quadril (m)
    public float BobRun = 0.07f;

    CharacterRig rig;
    float phase;          // fase do ciclo completo (2 passos), rad
    float blend;          // 0 parado -> 1 andando/correndo
    float crouchBlend;    // 0 em pé -> 1 agachado
    float airBlend;       // 0 no chão -> 1 no ar
    float landSquash;     // impulso ao pousar
    float idleTime;
    Vector3 hipsBase;

    public float Phase => phase;
    public float Speed01 { get; private set; }

    void Awake()
    {
        rig = GetComponent<CharacterRig>();
        hipsBase = rig.Hips.localPosition;
        idleTime = Random.value * 10f;
    }

    /// <summary>Chamado todo frame pelo controlador com o estado real.</summary>
    public void Tick(float planarSpeed, bool grounded, bool crouching, float dt)
    {
        if (dt <= 0f) return;
        idleTime += dt;
        float s = rig.Height / 1.78f;
        float run01 = Mathf.Clamp01((planarSpeed - 2.6f) / 2.6f);
        Speed01 = run01;

        float targetBlend = planarSpeed > 0.12f ? 1f : 0f;
        blend = Mathf.MoveTowards(blend, targetBlend, dt * 6f);
        crouchBlend = Mathf.MoveTowards(crouchBlend, crouching ? 1f : 0f, dt * 8f);
        airBlend = Mathf.MoveTowards(airBlend, grounded ? 0f : 1f, dt * 7f);

        // Fase amarrada à distância: ciclo completo = 2 passos.
        float step = Mathf.Lerp(WalkStep, RunStep, run01) * s;
        if (grounded && planarSpeed > 0.05f)
            phase += dt * planarSpeed / (2f * step) * Mathf.PI * 2f;
        phase %= Mathf.PI * 2f;

        float legLen = rig.LegLength;
        // Pé ±meio passo do quadril; rotação do quadril + joelho completam
        // a passada, por isso 0.85 (senão o pé acelera no meio do apoio).
        float swing = Mathf.Asin(Mathf.Clamp(step * 0.5f / legLen, 0f, 0.92f)) * 0.85f;
        float armSwing = Mathf.Lerp(ArmSwingWalk, ArmSwingRun, run01);
        float kneeMax = Mathf.Lerp(KneeBendWalk, KneeBendRun, run01);
        float bob = Mathf.Lerp(BobWalk, BobRun, run01) * s;

        PoseLeg(rig.HipL, rig.KneeL, rig.AnkleL, phase, swing, kneeMax, run01);
        PoseLeg(rig.HipR, rig.KneeR, rig.AnkleR, phase + Mathf.PI, swing, kneeMax, run01);
        PoseArm(rig.ShoulderL, rig.ElbowL, phase + Mathf.PI, armSwing, run01);
        PoseArm(rig.ShoulderR, rig.ElbowR, phase, armSwing, run01);

        // Quadril: bob (2x por ciclo), balanço lateral e rotação
        float bobY = -Mathf.Abs(Mathf.Cos(phase)) * bob * blend;
        float swayX = Mathf.Sin(phase) * 0.022f * s * blend;
        float idleSway = Mathf.Sin(idleTime * 0.55f) * 0.012f * (1f - blend);
        landSquash = Mathf.MoveTowards(landSquash, 0f, dt * 5f);
        float crouchDrop = crouchBlend * 0.42f * s;
        rig.Hips.localPosition = hipsBase + new Vector3(
            swayX + idleSway,
            bobY - crouchDrop - landSquash * 0.10f * s,
            crouchBlend * -0.06f * s);
        rig.Hips.localEulerAngles = new Vector3(
            crouchBlend * 18f,
            Mathf.Sin(phase) * 7f * blend,
            Mathf.Sin(phase) * 4.5f * blend + Mathf.Sin(idleTime * 0.55f) * 1.6f * (1f - blend));

        // Tronco: inclina para frente com a velocidade, contra-rotação dos ombros
        float lean = Mathf.Lerp(2f, 13f, run01) * blend + crouchBlend * 26f;
        rig.Spine.localEulerAngles = new Vector3(lean * 0.55f, -Mathf.Sin(phase) * 5f * blend, 0f);
        float breath = Mathf.Sin(idleTime * 1.5f) * (1f - blend * 0.6f);
        rig.Chest.localEulerAngles = new Vector3(lean * 0.45f + breath * 0.8f,
            -Mathf.Sin(phase) * 6f * blend, Mathf.Sin(phase) * 2.5f * blend);
        rig.Chest.localScale = Vector3.one * (1f + breath * 0.012f);

        // Cabeça estabilizada: compensa tronco/quadril, olhar vivo no idle
        float lookYaw = Mathf.Sin(idleTime * 0.35f) * 14f * (1f - blend)
                      + Mathf.Sin(idleTime * 0.9f) * 3f * (1f - blend);
        rig.Head.localEulerAngles = new Vector3(
            -lean * 0.75f + Mathf.Sin(phase * 2f) * 1.6f * blend,
            lookYaw + Mathf.Sin(phase) * 3f * blend,
            -Mathf.Sin(phase) * 2f * blend);
        rig.Neck.localEulerAngles = new Vector3(-lean * 0.25f, 0f, 0f);
    }

    void PoseLeg(Transform hip, Transform knee, Transform ankle,
        float ph, float swing, float kneeMax, float run01)
    {
        float s = rig.Height / 1.78f;
        // Coxa: seno puro; no idle volta ao neutro pelo blend.
        float thigh = -ShapeSin(ph) * swing * blend;
        // Joelho: dobra forte quando a perna balança para frente
        // (sin descendo de +1 p/ -1), quase estica no apoio.
        float swingPhase = Mathf.Clamp01(-Mathf.Cos(ph) * 0.5f + 0.5f);
        float kneeBend = (0.08f + Mathf.Pow(swingPhase, 1.6f) * kneeMax) * blend;
        // Tornozelo: ponta do pé no empurrão, pé plano no apoio.
        float ankleAng = (Mathf.Sin(ph - 0.9f) * 0.45f + 0.1f) * blend;

        // Pose aérea: uma perna recolhida, outra estendida
        float airThigh = (hip == rig.HipL ? -0.55f : 0.30f);
        float airKnee = (hip == rig.HipL ? 1.15f : 0.45f);
        thigh = Mathf.Lerp(thigh, airThigh, airBlend);
        kneeBend = Mathf.Lerp(kneeBend, airKnee, airBlend);
        ankleAng = Mathf.Lerp(ankleAng, 0.55f, airBlend);

        // Agachado: coxa sobe, joelho dobra fundo, tornozelo compensa
        thigh = Mathf.Lerp(thigh, -1.25f, crouchBlend);
        kneeBend = Mathf.Lerp(kneeBend, 2.05f, crouchBlend);
        ankleAng = Mathf.Lerp(ankleAng, -0.80f, crouchBlend);

        hip.localEulerAngles = new Vector3(thigh * Mathf.Rad2Deg, 0f,
            (hip == rig.HipL ? -1f : 1f) * (1.5f + crouchBlend * 7f));
        knee.localEulerAngles = new Vector3(kneeBend * Mathf.Rad2Deg, 0f, 0f);
        ankle.localEulerAngles = new Vector3(ankleAng * Mathf.Rad2Deg, 0f, 0f);
        _ = s;
    }

    void PoseArm(Transform shoulder, Transform elbow, float ph,
        float armSwing, float run01)
    {
        float side = shoulder == rig.ShoulderL ? -1f : 1f;
        // Braço relaxado: balanço oposto à perna do mesmo lado,
        // leve abertura lateral (não cola no corpo nem abre demais).
        float swing = -ShapeSin(ph) * armSwing * blend;
        float idleSwing = Mathf.Sin(idleTime * 1.5f + (side < 0 ? 0f : 0.4f))
                          * 0.03f * (1f - blend);
        float airSwing = side < 0 ? -0.9f : -0.55f; // braços sobem no pulo
        swing = Mathf.Lerp(swing + idleSwing, airSwing, airBlend);
        swing = Mathf.Lerp(swing, -0.35f, crouchBlend);
        shoulder.localEulerAngles = new Vector3(
            swing * Mathf.Rad2Deg, 0f, side * (7f + run01 * 3f * blend + airBlend * 22f));

        // Cotovelo: sempre um pouco dobrado, dobra mais correndo e
        // acompanha o balanço (fecha quando o braço vem para frente).
        float elbowBend = 0.28f + run01 * 0.75f * blend
                        + Mathf.Max(0f, Mathf.Sin(ph)) * 0.35f * blend;
        elbowBend = Mathf.Lerp(elbowBend, 0.85f, airBlend);
        elbowBend = Mathf.Lerp(elbowBend, 0.55f, crouchBlend);
        elbow.localEulerAngles = new Vector3(-elbowBend * Mathf.Rad2Deg, 0f, 0f);
    }

    /// Seno achatado (perto de onda triangular): o pé de apoio viaja
    /// a velocidade quase constante em vez de acelerar no meio do passo.
    static float ShapeSin(float ph) =>
        Mathf.Asin(0.92f * Mathf.Sin(ph)) / Mathf.Asin(0.92f);

    public void OnLanded(float impactSpeed)
    {
        landSquash = Mathf.Clamp01(impactSpeed / 9f);
    }
}
