using UnityEngine;
using UnityEngine.InputSystem;

public class CameraController : MonoBehaviour
{
    [SerializeField] float slerpSpeed = 1.0f;
    [SerializeField] Vector2 sens;
    [SerializeField] InputActionReference look;
    [SerializeField] Transform pivot;
    [SerializeField] int fps = 60;
    Quaternion initRot;
    void Awake()
    {
        Application.targetFrameRate = fps;
        initRot = pivot.localRotation;
    }
    private void OnEnable()
    {
        look.action.Enable();
    }
    private void OnDisable()
    {
        look.action.Disable();
    }

    void LateUpdate()
    {
        var input = look.action.ReadValue<Vector2>();
        if (input.sqrMagnitude <= 0.01f) pivot.localRotation = Quaternion.Slerp(pivot.localRotation, initRot, slerpSpeed * Time.deltaTime);
        else pivot.localEulerAngles += new Vector3(sens.y * input.y, sens.x * input.x);
    }
}
