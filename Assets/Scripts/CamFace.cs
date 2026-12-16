using UnityEngine;

public class CamFace : MonoBehaviour
{
    public Vector3 rotSpeed;
    public Vector3 offset;
    Vector3 rot;
    private void Update()
    {
        transform.rotation = Camera.main.transform.rotation;
        rot += rotSpeed * Time.deltaTime;

        transform.eulerAngles += rot + offset;
    }
}
