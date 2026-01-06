# Clarity SDK Crash Reproduction (MVP)

⚠️ The Issue
The application crashes with EXC_BAD_ACCESS (code=1) on Thread 1 (Main Thread).

#### MVP Stack Trace
![MVP Stack Trace](/images/mvp_stack_trace.png)


#### Production Stack Trace
![MVP Stack Trace](/images/production_stack_trace.png)



## Setup Instructions
1. Configure Project ID Open AppDelegate.swift and replace <PROJECT_ID> with your test project ID:

```Swift

let clarityConfig = ClarityConfig(projectId: "<PROJECT_ID>")
ClaritySDK.initialize(config: clarityConfig)
```
2. Build and Run

- Environment: Xcode 16.1

- Target: iOS 18.0

## How to Reproduce
Please note that reproduction in this MVP is slightly different from the production project:

- Production Behavior: The crash occurs more often when navigating to the second page.

- MVP Behavior: To trigger the crash in this simplified environment:

1. Launch the app.

2. Immediately and rapidly navigate/scroll to the second page.

3. If it doesn't crash on the first try, please Stop and Re-build/Re-run the app and repeat the fast navigation. It usually triggers within 3-4 attempts.