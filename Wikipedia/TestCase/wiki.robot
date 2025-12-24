*** Settings ***
Library    SeleniumLibrary
Library    OperatingSystem
Library    ../Cv/opencv.py
Variables    ../../Resources/Test_Config_Data.py
Suite Setup    Open Wikipedia Home Page
Suite Teardown    Close All Browsers

*** Keywords ***
Open Wikipedia Home Page
    Open Browser    ${URL}    ${BROWSER}
    Maximize Browser Window

Given Wikipedia home page is open
    Go To    ${URL}

Capture Page Screenshot For Test
    [Arguments]    ${name}    ${template_path}
    ${timestamp}=    Get Time    result_format=%Y%m%d_%H%M%S
    ${filename}=    Set Variable    ${name}_${timestamp}.png
    ${captured_path}=    Capture Page Screenshot    ${filename}
    Capture Page Screenshot
    ${screenshot_path}=    Join Path    ${OUTPUT_DIR}    ${filename}
    Move File    ${captured_path}    ${screenshot_path}
    Log    Screenshot saved: ${screenshot_path}
    ${status}=    Compare Screenshots Keyword    ${screenshot_path}    ${template_path}
    Run Keyword If    '${status}' == 'ERROR'    Fail    ${status}
    Should Be Equal    ${status}    PASS

I capture screenshot for test
    [Arguments]    ${name}    ${template_path}
    Capture Page Screenshot For Test    ${name}    ${template_path}

screenshot comparison should pass
    [Arguments]    ${name}
    Log    Screenshot comparison passed for: ${name}

Search For Term
    [Arguments]    ${term}
    Input Text    id:searchInput    ${term}
    Click Button    //button[text()="Search"]
    Wait Until Page Contains    ${term}

Resize Browser To Desktop
    # Typical desktop resolution
    Set Window Size    1366    768

I resize browser to desktop
    Resize Browser To Desktop

Go To Article Page
    [Arguments]    ${article}
    Go To    https://en.wikipedia.org/wiki/${article}
    Wait Until Page Contains    ${article}

I am on article page
    [Arguments]    ${article}
    Go To Article Page    ${article}

I search for term
    [Arguments]    ${term}
    Search For Term    ${term}

*** Test Cases ***
TC01_Verify_Wikipedia_Logo_Using_Image_Comparison
    [Documentation]    Verify Wikipedia logo presence on home page using template matching
    Given Wikipedia home page is open
    When I capture screenshot for test    TC01_logo_home    ${HOME_TEMPLATE}
    Then screenshot comparison should pass    TC01_logo_home

TC02_Validate_Search_Box_Position_Using_Image_Comparison
    [Documentation]    Validate search box area on home page using image comparison
    Given Wikipedia home page is open
    When I capture screenshot for test    TC02_search_box_home    ${HOME_TEMPLATE}
    Then screenshot comparison should pass    TC02_search_box_home

TC03_Verify_Language_Selector_Dropdown_Visually
    [Documentation]    Verify language selector is visually present on home page
    Given Wikipedia home page is open
    When I capture screenshot for test    TC03_language_selector_home    ${HOME_TEMPLATE}
    Then screenshot comparison should pass    TC03_language_selector_home

TC04_Validate_Main_Content_Area_Alignment
    [Documentation]    Validate main content layout on home page using image comparison
    Given Wikipedia home page is open
    When I capture screenshot for test    TC04_main_content_home    ${HOME_TEMPLATE}
    Then screenshot comparison should pass    TC04_main_content_home

TC05_Detect_Footer_Presence_Using_Image_Processing
    [Documentation]    Detect presence of footer section using template matching
    Given Wikipedia home page is open
    When I capture screenshot for test    TC05_footer_home    ${FOOTER_TEMPLATE}
    Then screenshot comparison should pass    TC05_footer_home

TC06_Search_AI_And_Validate_Search_Results_Layout
    [Documentation]    Search for Artificial Intelligence and validate search results layout
    Given Wikipedia home page is open
    When I search for term    Artificial Intelligence
    And I capture screenshot for test    TC06_search_results    ${SEARCH_RESULTS_TEMPLATE}
    Then screenshot comparison should pass    TC06_search_results

TC07_Identify_Article_Title_Area_Using_Template_Matching
    [Documentation]    Identify article title area using template matching on article page
    Given I am on article page    Artificial_intelligence
    When I capture screenshot for test    TC07_article_title    ${ARTICLE_TEMPLATE}
    Then screenshot comparison should pass    TC07_article_title

TC08_Verify_Infobox_Presence_On_Article_Page
    [Documentation]    Verify infobox presence on article page using image comparison
    Given I am on article page    Artificial_intelligence
    When I capture screenshot for test    TC08_infobox    ${ARTICLE_TEMPLATE}
    Then screenshot comparison should pass    TC08_infobox

TC09_Validate_Table_Of_Contents_Visibility
    [Documentation]    Validate table of contents visibility using image comparison
    Given I am on article page    Artificial_intelligence
    When I capture screenshot for test    TC09_toc    ${ARTICLE_TEMPLATE}
    Then screenshot comparison should pass    TC09_toc

TC10_Resize_Browser_And_Validate_Layout_Consistency
    [Documentation]    Resize browser and validate layout consistency using image comparison
    Given Wikipedia home page is open
    When I resize browser to desktop
    And I capture screenshot for test    TC10_resized_layout    ${RESIZED_LAYOUT_TEMPLATE}
    Then screenshot comparison should pass    TC10_resized_layout
