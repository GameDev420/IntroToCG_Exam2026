Shader "Custom/Dissolve"
{
    Properties
    {
        [HDR] _BaseColor("Base Color", Color) = (1, 1, 1, 1)
        [MainTexture] _BaseMap("Base Map", 2D) = "white" {}

        [Space]
        _Shininess("Shininess", Float) = 30.0
        _SpecIntensity("Specular Intensity", Float) = 1.0
        [Space]
        _SHIntensity("SH Intensity", Float) = 1.0

        [Space]
        _NoiseMap("Noise Map", 2D) = "white" {}
        _DissolveAmount("Dissolve Amount", Range(0,1)) = 0.0
        [Space]
        [HDR] _EdgeColor("Edge Color", Color) = (1,1,1,1)
        _EdgeWidth("Edge Width", Float) = 0.1
        _EdgeFeather("Edge Feather", Float) = 0.0

        [HDR] _ShadowColor("Shadow Color", Color) = (1,1,1,1)
    }

    SubShader
    {
        Tags { "RenderType" = "Transparent" "Queue" = "Transparent" "RenderPipeline" = "UniversalPipeline" }

        Blend SrcAlpha OneMinusSrcAlpha
        Cull Off

        Stencil
        {
            Ref 1
            Comp NotEqual
        }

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
                float3 normalWS : TEXCOORD2;
                float2 uv : TEXCOORD0;
                float2 noiseUV : TEXCOORD1;
            };

            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);
            
            TEXTURE2D(_NoiseMap);
            SAMPLER(sampler_NoiseMap);

            CBUFFER_START(UnityPerMaterial)
                half4 _BaseColor;
                float4 _BaseMap_ST;

                half4 _ShadowColor;

                float _Shininess;
                float _SpecIntensity;

                float _SHIntensity;

                float4 _NoiseMap_ST;
                float _DissolveAmount;

                half4 _EdgeColor;
                float _EdgeWidth;
                float _EdgeFeather;
            CBUFFER_END

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                OUT.positionHCS = TransformObjectToHClip(IN.positionOS.xyz);
                OUT.normalWS = TransformObjectToWorldNormal(IN.normalOS);
                OUT.uv = TRANSFORM_TEX(IN.uv, _BaseMap);
                OUT.noiseUV = TRANSFORM_TEX(IN.uv, _NoiseMap);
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
                float specValue = pow(nDotL, _Shininess);
                finalColor.rgb += specValue * mainLight.color * _SpecIntensity;
                finalColor.rgb += SampleSH(normalWS) * _SHIntensity * albedo.rgb;

                float noise = SAMPLE_TEXTURE2D(_NoiseMap, sampler_NoiseMap, IN.noiseUV).r;
                
                float diff = noise - _DissolveAmount;
                clip(diff);

                float edge = 1.0 - smoothstep(_EdgeWidth - _EdgeFeather, _EdgeWidth + _EdgeFeather, diff);
                finalColor = lerp(finalColor, _EdgeColor, edge);
                
                return finalColor;
            }
            ENDHLSL
        }
    }
}
