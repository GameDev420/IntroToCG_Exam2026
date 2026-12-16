# IntroToCG_Exam2026

# Stencil

Of all the shader techniques we've learned this semester, stencils are what I am least comfortable with. I mostly understand the concept, but have not had much practice with implementing them on my own time. Thus, my shaders using it are fairly similar to what was used in-class, but at least better suited for what I had in mind. Specifically, both the stencil read and write shaders are mostly identical to the examples, but their usage in the scene is unique such that it makes the enemy look magical at a baseline, as materials that write to the stencil buffer are placed inside the enemy mesh and rotate with the camera and with time to give the impression of rotating holes in the enemy's appearance. The only change I made to the write/front shader was to disable culling, as the continuous rotation would often lead to the quads flipping sides. Similarly, the actual stencil operations in the read shader is identical, but was added to the dissolve shader below so it would apply to the enemy. While I wish the shaders were more unique and would provide softer edges visually (which could be done by other means, given the time), I am hoping this serves as an okay submission.

<img width="235" height="208" alt="image" src="https://github.com/user-attachments/assets/c3ab11a8-16fb-4268-b1d1-8ed20953f89a" />



# Culling

I believe a dissolve shader is appropriate for the enemy in the example shown due to its otherworldly appearance, and meets the culling expectation due to typically wanting the back faces to not be culled regardless of normals. Set in a fantasy world with magic and monsters, having the enemy either partially dissolve as an idle motion or fully dissolve after being defeated would yield an interesting visual experience. To accomplish this, I made a basic noise texture in Photoshop to determine which areas dissolve at what threshold, sample it in the shader, then use HLSL's clip function to discard pixels with a noise value below zero when subtracted by the dissolve amount. This creates the underlying dissolve functionality, but does not look too polished without an edge color or similar effect. Using the difference between the noise value and dissolve amount calculated previously, we can use it as the input for a step function, using a width parameter for the threshold, to determine how close to zero (clipped) for each pixel to be determined either an edge or regular-colored fragment. I used the smoothstep function here to see if an interpolated step value would look more effective, but left the feathering parameter at zero after realizing it looks worse for this particular use case.
I did also add the above lighting shader's functionality to this dissolve shader to make sense with the rest of the scene, although all color parameters (base, edge, and shadow) are HDR and, paired with configurable specular and spherical harmonics values/intensities, can even look as if lighting was not implemented if desired (like in the given screenshot, although creature there looks more ethereal rather than a 3D entity).

<img width="770" height="592" alt="image" src="https://github.com/user-attachments/assets/f7d3b07b-6de8-4453-ae05-34d966449820" />

# First Choice (Lighting)
The basic lighting/surface shader is used for the scene's walls, floor, and basic objects (player and background statues). As such, it supports a color texture and tint, Lambertian lighting, specular highlights, and spherical harmonics in the scene, all of which are customizable per material. While not overly distinct, the largest unique feature here would be the shadow color parameter, which interpolates base colors based on main light angular contribution (realizing now I should have made it between tints, but alas), which is especially noticeable in the enemy material as even fully shadowed surfaces have a blue tint.

<img width="527" height="536" alt="image" src="https://github.com/user-attachments/assets/59a429e1-36da-403a-9701-0c997475880a" />


# Second Choice (Transparency)

This shader is fairly lacklustre as I was planning to use the dissolve shader here and have something less interesting for the culling requirement, but it still provides important visual elements nonetheless. This shader simply takes a outputs the result of a texture and tint, much like default unlit shaders, but supports transparency in fragments via the alpha channel. This was only used for drop shadows as a performant alternative to calculating shadows mathematically while still blending in with the rest of the scene - even more so when comprised of 3D primitives.

<img width="446" height="459" alt="image" src="https://github.com/user-attachments/assets/23644976-9290-437b-8047-e9ce07333dca" />
<img width="411" height="458" alt="image" src="https://github.com/user-attachments/assets/566d34ba-1dcc-4aa2-8cbc-4c8564e35b31" />

