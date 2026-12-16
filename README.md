# IntroToCG_Exam2026

# Stencil

# Culling

# First Choice (Lighting)
- General shader used for the walls, ground, and characters

* note that I am part colorblind (red-green), so the walls especially may not be representative of the colors shown in the screenshot.

# Second Choice (Dissolve)

I believe a dissolve shader is appropriate for the enemy in the example shown due to its otherworldly appearance. Set in a fantasy world with magic and monsters, having the enemy either partially dissolve as an idle motion or fully dissolve after being defeated would yield an interesting visual experience.
I did also add the above lighting shader's functionality to this dissolve shader to make sense with the rest of the scene, although all color parameters (base, edge, and shadow) are HDR and, paired with configurable specular and spherical harmonics values/intensities, can even look as if lighting was not implemented if desired (like in the given screenshot, although creature there looks more ethereal rather than a 3D entity).

<img width="770" height="592" alt="image" src="https://github.com/user-attachments/assets/f7d3b07b-6de8-4453-ae05-34d966449820" />
