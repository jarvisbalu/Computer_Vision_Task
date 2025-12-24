import cv2
import os

def compare_screenshots_with_template_matching(
    screenshot_path,
    template_path,
    threshold=0.8,
    method=cv2.TM_CCOEFF_NORMED,
):
    """
    Compare screenshot with template using OpenCV template matching
    
    Args:
        screenshot_path: Path to full screenshot (larger image)
        template_path: Path to template image (smaller reference)
        threshold: Match score threshold (0.0-1.0)
        method: OpenCV matching method
    
    Returns:
        dict: Match result with score, location, and status
    """
    
    # Check if files exist
    if not os.path.exists(screenshot_path):
        return {"error": f"Screenshot not found: {screenshot_path}"}
    
    if not os.path.exists(template_path):
        return {"error": f"Template not found: {template_path}"}
    
    # Load images in grayscale
    screenshot = cv2.imread(screenshot_path, 0)
    template = cv2.imread(template_path, 0)
    
    if screenshot is None or template is None:
        return {"error": "Failed to load one or both images"}
    
    # Perform template matching
    result = cv2.matchTemplate(screenshot, template, method)
    min_val, max_val, min_loc, max_loc = cv2.minMaxLoc(result)
    
    # Calculate match status
    is_match = max_val >= threshold
    top_left = max_loc
    bottom_right = (top_left[0] + template.shape[1], top_left[1] + template.shape[0])
    
    # Draw rectangle on result for visualization (optional)
    result_image = cv2.cvtColor(screenshot, cv2.COLOR_GRAY2BGR)
    cv2.rectangle(result_image, top_left, bottom_right, (0, 255, 0), 3)
    cv2.putText(result_image, f"Score: {max_val:.3f}", (10, 30), 
                cv2.FONT_HERSHEY_SIMPLEX, 1, (0, 255, 0), 2)
    
    output_path = "match_result.png"
    cv2.imwrite(output_path, result_image)
    
    return {
        "status": "PASS" if is_match else "FAIL",
        "match_score": float(max_val),
        "threshold": threshold,
        "location": {
            "top_left": top_left,
            "bottom_right": bottom_right
        },
        "template_size": template.shape[::-1],
        "screenshot_size": screenshot.shape[::-1],
        "visualization": output_path
    }

def compare_screenshots_keyword(screenshot_path, template_path, threshold=0.8):
    """
    Robot Framework keyword wrapper.

    Args:
        screenshot_path: Latest screenshot path provided by the Robot test.
        template_path: Reference template path.
        threshold: Match threshold (default 0.8).

    Returns:
        str: "PASS" or "FAIL" to allow flow control in Robot.
    """

    result = compare_screenshots_with_template_matching(
        screenshot_path=screenshot_path,
        template_path=template_path,
        threshold=threshold,
    )

    # If there was an error, surface it directly to Robot
    if "error" in result:
        return f"ERROR: {result['error']}"

    # Return status so Robot can decide to stop execution
    return result["status"]
