Shader "Custom/Surface"
{
    Properties
    {
        [MainColor] _BaseColor("Base Color", Color) = (1, 1, 1, 1)
        [MainTexture] _BaseMap("Base Map", 2D) = "white" {}

        _ShadowColor("Shadow Color", Color) = (1,1,1,1)

        [Space]
        _Shininess("Shininess", Float) = 30.0
        _SpecIntensity("Specular Intensity", Float) = 1.0
        [Space]
        _SHIntensity("SH Intensity", Float) = 1.0
    }

    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float3 normalWS : TEXCOORD1;
                float2 uv : TEXCOORD0;
            };

            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);

            CBUFFER_START(UnityPerMaterial)
                half4 _BaseColor;
                float4 _BaseMap_ST;
                
                half4 _ShadowColor;

                float _Shininess;
                float _SpecIntensity;

                float _SHIntensity;
            CBUFFER_END

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                OUT.positionHCS = TransformObjectToHClip(IN.positionOS.xyz);
                OUT.normalWS = TransformObjectToWorldNormal(IN.normalOS);
                OUT.uv = TRANSFORM_TEX(IN.uv, _BaseMap);
                return OUT;
            }

            half4 frag(Varyings IN) : SV_Target
            {
                half4 albedo = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, IN.uv) * _BaseColor;

                float3 normalWS = SafeNormalize(IN.normalWS);

                float3 viewDir = GetWorldSpaceNormalizeViewDir(IN.positionHCS);

                Light mainLight = GetMainLight();
                float nDotL = saturate(dot(normalWS, mainLight.direction));

                half4 finalColor;
                finalColor = lerp(_ShadowColor, albedo, nDotL);

                // Forgot the formula, this appears to do fine for the scene
                float specValue = pow(nDotL, _Shininess);
                finalColor.rgb += specValue * mainLight.color * _SpecIntensity;

                finalColor.rgb += SampleSH(normalWS) * _SHIntensity * albedo.rgb;

                return finalColor;
            }
            ENDHLSL
        }
    }
}
