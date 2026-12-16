using UnityEngine;

public class DissolveController : MonoBehaviour
{
    [SerializeField] float speed = 1.0f;
    [SerializeField] float min = 0.0f;
    [SerializeField] float max = 1.0f;
    Renderer rend;

    void Awake(){
        rend = GetComponent<Renderer>();
    }

    void Update()
    {
        rend.material.SetFloat("_DissolveAmount", Unity.Mathematics.math.remap(1.0f, 1.0f, min, max, Mathf.Sin(Time.time * speed)));
    }
}
