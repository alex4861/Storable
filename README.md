# 🧩 Storable — A Lightweight StorageKey Auto-Generator for Vapor

**Storable** is a Swift macro that eliminates all the boilerplate required to use Vapor’s `StorageKey`–based dependency injection pattern.
With a single attribute:

```swift
@Storable var auth: AuthService
```

the macro automatically generates:

- A strongly typed `StorageKey` struct
- A computed `get` accessor that retrieves the service from `Application.storage`
- A `set` accessor to register the value
- Compiler-checked storage safety
- Zero runtime configuration beyond the assignment

Storable makes Vapor service registration **clean**, **type-safe**, and maintainable, removing dozens of lines of repetitive code per service.

---

## 🚀 Why Storable Exists

In Vapor, storing services inside `Application.storage` typically requires the following boilerplate:

```swift
extension Application.Services {
    private struct AuthServiceKey: StorageKey {
        typealias Value = AuthService
    }

    var auth: AuthService {
        get {
            guard let value = application.storage[AuthServiceKey.self] else {
                fatalError("AuthService not configured")
            }
            return value
        }
        nonmutating set {
            application.storage[AuthServiceKey.self] = newValue
        }
    }
}
```

This pattern is repeated for every module or service.

**Storable reduces all of that to a single line.**

---

## ⚡ What Storable Generates

Given:

```swift
@Storable var auth: AuthService
```
Storable expands into:

✔ A computed accessor

```swift
get {
    guard let service = application.storage[AuthKey.self] else {
        fatalError("Storable value for key AuthKey not found")
    }
    return service
}

nonmutating set {
    application.storage[AuthKey.self] = newValue
}
```
✔ A `StorageKey`

```swift
private struct AuthKey: StorageKey {
    typealias Value = AuthService
}
```

✔ Auto-namespacing and type inference

The macro derives the associated `StorageKey` name and type directly from the property.

---

## 🛠 Usage

1. Import the macro

```swift
import Storable
```

2. Use inside an extension of `Application.Services` (recommended Vapor pattern)

```swift
extension Application.Services {
    @Storable var auth: AuthService
    @Storable var users: UserRepository
    @Storable var orgs: OrganizationRepository
}
```
3. Register services in `configure.swift`

```swift
app.services.auth = AuthService(...)
app.services.users = UserRepository(...)
```
Done.

No extra boilerplate.
No manual StorageKeys.
No typos.
Full type safety.

---

## 🧱 Macro Internals

Storable provides two expansions:

### @attached(accessor)

Generates the computed getter/setter that talk to `application.storage`.

### @attached(peer)

Generates a unique `StorageKey` peer type per property.

The macro validates:

- The attribute is applied to a `var`
- The variable is a stored property
- A type annotation is present

If any condition fails, it emits a compile-time error.

---

## 🔒 Safety Guarantees

- Compile-time validation of supported declarations
- Runtime `fatalError` with descriptive messages if a service is accessed before being configured
- Type-checked storage via `Application.storage[Key.self]`
- No duplicated or conflicting StorageKeys

---

## 🔧 Installation

Add the package to your Package.swift:

```swift
.package(url: "https://github.com/alex4861/Vapor-Storable.git", from: "1.0.0")
```

Then add it to your backend target:

```swift
.target(
    name: "App",
    dependencies: [
        .product(name: "Storable", package: "Storable")
    ]
)
```

## 📦 Ideal Use Cases

- Vapor dependency injection
- Modular architectures (Auth, Users, Projects, Billing, etc.)
- Large backends with many services
- Multi-tenant or multi-module services
- Reducing boilerplate in onboarding new devs
- Creating framework-like structure for Vapor apps

## 🧭 Project Status

This macro is stable for production use in Vapor 4 and Swift 5.9/6.x environments.

## 💬 Contributing

Contributions, improvements, and new macro ideas are welcome.
Issues and PRs encouraged.
