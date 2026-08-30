import LocalAuthentication

enum AppLockAuthenticator {
    static func canUseBiometrics() -> Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    static func authenticate() async throws {
        let context = LAContext()
        context.localizedCancelTitle = "取消"
        try await context.evaluatePolicy(
            .deviceOwnerAuthentication,
            localizedReason: "解锁 Tally 以查看你的账目"
        )
    }
}
