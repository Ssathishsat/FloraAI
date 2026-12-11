# Plant Identification Methodology and Limitations

## How AI Plant Identification Works

AI plant identification systems use deep learning models trained on large datasets of labeled plant photographs. The model extracts visual features from the image and matches them to known plant species.

### PlantNet System
PlantNet uses a convolutional neural network approach. It was trained on millions of plant images with verified species labels. The system returns ranked candidates with confidence scores.

**Key limitations of image-based identification:**
1. Similar-looking species may be confused (look-alikes)
2. Image quality, angle, and lighting significantly affect accuracy
3. Juvenile vs. mature plants look different and may misidentify
4. Regional varieties may not appear in training data
5. Some species require microscopic examination for definitive identification
6. The model may not recognize all species globally

### Confidence Scores
- Confidence scores (0–1) indicate relative match probability
- A score of 0.8 does NOT mean 80% certainty; it means the top match is stronger than alternatives
- Low scores (<0.35) indicate ambiguous results requiring expert verification
- Scores are not provided by all identification APIs

### When Identification Should Not Be Trusted
- Blurry, dark, or partial images
- Multiple plant species in one image
- Heavily damaged or diseased plant parts
- Unusual color variants
- Identification of toxic vs. edible look-alikes

## Best Practices for Submitting Plant Images
1. Photograph in good natural light
2. Include leaves, flowers, and/or fruit if possible
3. Take multiple photos from different angles
4. Ensure the subject plant fills most of the frame
5. Avoid blurry or out-of-focus images

## References
- Pl@ntNet: https://plantnet.org
- Joly, A., et al. (2016). "A look inside the Pl@ntNet experience." Multimedia Systems.
- Van Horn, G., et al. (2018). "The iNaturalist Species Classification and Detection Dataset." CVPR.
