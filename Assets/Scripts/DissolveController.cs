using UnityEngine;
using UnityEngine.InputSystem;

public class DissolveController : MonoBehaviour
{
    [SerializeField] float speed = 1.0f;
    [SerializeField] float min = 0.0f;
    [SerializeField] float max = 1.0f;
    [SerializeField] InputActionReference toggleDissolve;
    bool dissolve = false;
    Renderer rend;
    float time;

    void Awake(){
        rend = GetComponent<Renderer>();
        time = 0;
    }

    private void OnEnable()
    {
        toggleDissolve.action.Enable();
    }
    private void OnDisable()
    {
        toggleDissolve.action.Disable();
    }

    void Update()
    {
        if (toggleDissolve.action.WasPerformedThisFrame())
        {
            dissolve = !dissolve;
        }

        if (dissolve)
        {
            time += Time.deltaTime;
            rend.material.SetFloat("_DissolveAmount", Unity.Mathematics.math.remap(-1.0f, 1.0f, min, max, Mathf.Sin(time * speed)));
        }
    }
}
