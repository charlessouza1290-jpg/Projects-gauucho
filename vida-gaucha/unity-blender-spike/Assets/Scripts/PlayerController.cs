using UnityEngine;

/// <summary>
/// Controlador dos dois protagonistas. Quem está ativo lê o teclado
/// (WASD relativo à câmera); o outro segue como companheiro com
/// steering simples + separação.
/// HOOK NAVMESH (futuro, fora do spike): trocar o steering por
/// NavMeshAgent + NavMeshSurface (pacote com.unity.ai.navigation)
/// quando o setor crescer e houver bake — a interface TickCompanion
/// já isola essa decisão.
/// </summary>
[RequireComponent(typeof(CharacterController), typeof(ProceduralAnimator))]
public class PlayerController : MonoBehaviour
{
    public float WalkSpeed = 2.4f;
    public float RunSpeed = 5.6f;
    public float CrouchSpeed = 1.3f;
    public float JumpHeight = 1.05f;
    public float Gravity = -19f;
    public float TurnSpeed = 11f;

    CharacterController cc;
    ProceduralAnimator anim;
    CharacterRig rig;
    Vector3 velocity;        // só Y é usado; XZ vem do input/steering
    float coyote, jumpBuffer;
    bool wasGrounded = true;
    float fallSpeed;

    public bool IsActive { get; set; }
    public bool Crouching { get; private set; }
    public float PlanarSpeed { get; private set; }
    public Vector3 Facing => rig.Visual.forward;

    void Awake()
    {
        cc = GetComponent<CharacterController>();
        anim = GetComponent<ProceduralAnimator>();
        rig = GetComponent<CharacterRig>();
        float s = rig.Height / 1.78f;
        cc.height = rig.Height * 0.96f;
        cc.radius = 0.30f * s;
        cc.center = new Vector3(0f, cc.height * 0.5f, 0f);
        cc.stepOffset = 0.35f;
        cc.slopeLimit = 50f;
        gameObject.layer = 8; // camada "Personagem": câmera ignora no SphereCast
    }

    public void TickActive(Transform cam, float dt)
    {
        float ix = (Input.GetKey(KeyCode.D) ? 1f : 0f) - (Input.GetKey(KeyCode.A) ? 1f : 0f);
        float iz = (Input.GetKey(KeyCode.W) ? 1f : 0f) - (Input.GetKey(KeyCode.S) ? 1f : 0f);
        Vector3 fwd = cam.forward; fwd.y = 0f; fwd.Normalize();
        Vector3 right = cam.right; right.y = 0f; right.Normalize();
        Vector3 wish = (fwd * iz + right * ix);
        if (wish.sqrMagnitude > 1f) wish.Normalize();

        bool run = Input.GetKey(KeyCode.LeftShift) || Input.GetKey(KeyCode.RightShift);
        Crouching = Input.GetKey(KeyCode.C) || Input.GetKey(KeyCode.LeftControl);
        float speed = Crouching ? CrouchSpeed : (run ? RunSpeed : WalkSpeed);
        Vector3 move = wish * speed;

        if (Input.GetKeyDown(KeyCode.Space)) jumpBuffer = 0.14f;
        else jumpBuffer -= dt;
        coyote = cc.isGrounded ? 0.12f : coyote - dt;

        ApplyGravityAndJump(dt, allowJump: true);
        cc.Move((move + Vector3.up * velocity.y) * dt);
        PlanarSpeed = new Vector2(cc.velocity.x, cc.velocity.z).magnitude;

        if (wish.sqrMagnitude > 0.001f)
            FaceTowards(wish, dt);
        UpdateCrouchHeight(dt);
        anim.Tick(PlanarSpeed, cc.isGrounded, Crouching, dt);
    }

    public void TickCompanion(PlayerController leader, float dt)
    {
        // Ponto de acompanhamento: atrás e ao lado de quem comanda.
        Vector3 anchor = leader.transform.position
                       - leader.Facing * 1.7f
                       + Vector3.Cross(Vector3.up, leader.Facing) * 0.85f;
        Vector3 to = anchor - transform.position; to.y = 0f;
        float dist = to.magnitude;

        // Separação: nunca gruda no líder
        Vector3 sep = transform.position - leader.transform.position; sep.y = 0f;
        if (sep.magnitude < 0.85f && sep.sqrMagnitude > 0.0001f)
            to += sep.normalized * (0.85f - sep.magnitude) * 2f;

        float speed = dist > 7f ? RunSpeed : dist > 2.4f ? WalkSpeed * 1.25f : 0f;
        Vector3 move = dist > 0.05f ? to.normalized * speed : Vector3.zero;
        Crouching = leader.Crouching && dist < 3f;

        ApplyGravityAndJump(dt, allowJump: false);
        cc.Move((move + Vector3.up * velocity.y) * dt);
        PlanarSpeed = new Vector2(cc.velocity.x, cc.velocity.z).magnitude;

        if (move.sqrMagnitude > 0.01f) FaceTowards(move, dt);
        else FaceTowards(leader.Facing, dt * 0.6f); // parado, olha p/ onde o líder olha
        UpdateCrouchHeight(dt);
        anim.Tick(PlanarSpeed, cc.isGrounded, Crouching, dt);
    }

    void ApplyGravityAndJump(float dt, bool allowJump)
    {
        if (cc.isGrounded && velocity.y < 0f)
        {
            if (!wasGrounded && fallSpeed > 2.5f) anim.OnLanded(fallSpeed);
            velocity.y = -2f;
        }
        if (allowJump && jumpBuffer > 0f && coyote > 0f && !Crouching)
        {
            velocity.y = Mathf.Sqrt(2f * -Gravity * JumpHeight);
            jumpBuffer = 0f; coyote = 0f;
        }
        velocity.y += Gravity * dt;
        fallSpeed = -velocity.y;
        wasGrounded = cc.isGrounded;
    }

    void UpdateCrouchHeight(float dt)
    {
        float target = rig.Height * (Crouching ? 0.62f : 0.96f);
        cc.height = Mathf.MoveTowards(cc.height, target, dt * 4f);
        cc.center = new Vector3(0f, cc.height * 0.5f, 0f);
    }

    void FaceTowards(Vector3 dir, float dt)
    {
        dir.y = 0f;
        if (dir.sqrMagnitude < 0.0001f) return;
        Quaternion target = Quaternion.LookRotation(dir.normalized);
        rig.Visual.rotation = Quaternion.Slerp(rig.Visual.rotation, target,
            1f - Mathf.Exp(-TurnSpeed * dt));
    }

    public void Teleport(Vector3 pos, float yawDeg)
    {
        cc.enabled = false;
        transform.position = pos;
        rig.Visual.rotation = Quaternion.Euler(0f, yawDeg, 0f);
        velocity = Vector3.zero;
        cc.enabled = true;
    }
}
