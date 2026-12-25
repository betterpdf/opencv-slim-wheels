import sys

import cv2
import numpy as np


def main() -> None:
    has_photo = "--with-photo" in sys.argv[1:]

    print("cv2.__version__:", cv2.__version__)
    print("cv2.__file__:", cv2.__file__)

    keywords = (
        "To be built:",
        "Disabled:",
        "Intel IPP:",
        "OpenCL:",
        "CPU/HW features:",
        "Baseline:",
        "requested:",
        "C++ Compiler:",
        "FFMPEG:",
        "JPEG:",
        "PNG:",
        "TIFF:",
        "WEBP:",
        "OpenEXR:",
        "MSMF:",
        "DirectX:",
    )
    for line in cv2.getBuildInformation().splitlines():
        if any(k in line for k in keywords):
            print(line)

    img = np.zeros((256, 256, 3), dtype=np.uint8)
    cv2.putText(img, "Test 123", (20, 120), cv2.FONT_HERSHEY_SIMPLEX, 1.0, (255, 255, 255), 2)
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    small = cv2.resize(gray, (128, 128), interpolation=cv2.INTER_AREA)
    blur = cv2.GaussianBlur(small, (5, 5), 0)
    kernel = np.ones((3, 3), np.uint8)
    morph = cv2.morphologyEx(blur, cv2.MORPH_CLOSE, kernel)
    _, bw = cv2.threshold(morph, 127, 255, cv2.THRESH_BINARY)
    num_labels, _, _, _ = cv2.connectedComponentsWithStats(bw)
    contours, _ = cv2.findContours(bw, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    rot_mat = cv2.getRotationMatrix2D((64, 64), 5.0, 1.0)
    rot = cv2.warpAffine(bw, rot_mat, (128, 128))
    pts1 = np.float32([[0, 0], [127, 0], [0, 127], [127, 127]])
    pts2 = np.float32([[4, 4], [123, 2], [2, 125], [125, 123]])
    persp_mat = cv2.getPerspectiveTransform(pts1, pts2)
    warped = cv2.warpPerspective(bw, persp_mat, (128, 128))
    edges = cv2.Canny(blur, 50, 150)
    _ = cv2.HoughLinesP(edges, 1, np.pi / 180, 10, minLineLength=10, maxLineGap=5)
    dist = cv2.distanceTransform(bw, cv2.DIST_L2, 3)
    ff = bw.copy()
    mask = np.zeros((130, 130), np.uint8)
    cv2.floodFill(ff, mask, (0, 0), 128)

    assert num_labels >= 1
    assert len(contours) >= 1
    assert rot.shape == (128, 128)
    assert warped.shape == (128, 128)
    assert dist.shape == (128, 128)

    if has_photo:
        denoised = cv2.fastNlMeansDenoising(gray, None, 10, 7, 21)
        inpaint_mask = np.zeros_like(gray)
        inpaint_mask[100:110, 100:110] = 255
        inpainted = cv2.inpaint(gray, inpaint_mask, 3, cv2.INPAINT_TELEA)
        assert denoised.shape == gray.shape
        assert inpainted.shape == gray.shape
        print("photo smoke tests passed")
    else:
        assert not hasattr(cv2, "fastNlMeansDenoising"), "unexpected photo symbol"
        assert not hasattr(cv2, "inpaint"), "unexpected photo symbol"
        print("confirmed photo module excluded")

    print("All smoke tests passed!")


if __name__ == "__main__":
    main()
