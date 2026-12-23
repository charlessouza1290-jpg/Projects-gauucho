using UnityEngine;

/// <summary>
/// Câmera 3ª pessoa sobre-o-ombro (mouse orbita, scroll zoom) e
/// 1ª pessoa na tecla V. Colisão por SphereCast ignorando a camada
/// dos personagens (8), para não entrar em muro/casa.
/// </summary>
public class CameraRig : MonoBehaviour
{
    public float Sensitivity = 2.6f;
    public float MinPitch = -38f, MaxPitch = 55f;
    public bool FirstPerson { get; private set; }

    Transform target;
    CharacterRig targetRig;
    float yaw = 0f, pitch = 14f // atrás (sul), olhando p/ Dorival (+Z), distance = 4.6f;
    Vector3 smoothPos;
    bool initialized;

    public void SetTarget(PlayerController pc)
    {
        target = pc.transform;
        targetRig = pc.GetComponent<CharacterRig>();
        ApplyHeadVisibility();
    }

    public void ToggleFirstPerson()
    {
        FirstPerson = !FirstPerson;
        ApplyHeadVisibility();
    }

    void ApplyHeadVisibility()
    {
        if (targetRig == null) return;
        // 1ª pessoa: esconde o corpo inteiro (senão o peito tapa a tela)
        foreach (var r in targetRig.GetComponentsInChildren<Renderer>())
            r.enabled = !FirstPerson;
    }

    void LateUpdate()
    {
        if (target == null) return;
        float dt = Time.deltaTime;

        if (Cursor.lockState == CursorLockMode.Locked)
        {
            yaw += Input.GetAxis("Mouse X") * Sensitivity;
            pitch = Mathf.Clamp(pitch - Input.GetAxis("Mouse Y") * Sensitivity,
                MinPitch, MaxPitch);
        }
        float scroll = Input.GetAxis("Mouse ScrollWheel");
        distance = Mathf.Clamp(distance - scroll * 3.2f, 2.2f, 7.5f);

        Quaternion rot = Quaternion.Euler(pitch, yaw, 0f);
        Vector3 headPos = target.position + Vector3.up * (targetRig.Height * 0.92f);

        Vector3 desired;
        if (FirstPerson)
        {
            desired = headPos + rot * new Vector3(0f, 0.02f, 0.06f);
            transform.position = desired;
        }
        else
        {
            Vector3 pivot = target.position + Vector3.up * (targetRig.Height * 0.82f);
            Vector3 offset = rot * new Vector3(0.58f, 0.12f, -distance); // sobre o ombro direito
            desired = pivot + offset;
            // Não atravessa parede: encurta a distância se houver obstáculo
            Vector3 dir = desired - pivot;
            float len = dir.magnitude;
            int mask = ~(1 << 8);
            if (Physics.SphereCast(pivot, 0.22f, dir.normalized, out RaycastHit hit, len, mask))
                desired = pivot + dir.normalized * Mathf.Max(0.6f, hit.distance - 0.1f);
            if (!initialized) { smoothPos = desired; initialized = true; }
            smoothPos = Vector3.Lerp(smoothPos, desired, 1f - Mathf.Exp(-18f * dt));
            transform.position = smoothPos;
        }
        transform.rotation = rot;
    }
}
