enum InstanceNaming {
    static func uniqueName(for base: String, avoiding names: Set<String>) -> String {
        guard names.contains(base) else { return base }
        var suffix = 2
        while names.contains("\(base) \(suffix)") { suffix += 1 }
        return "\(base) \(suffix)"
    }
}
