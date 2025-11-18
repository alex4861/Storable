import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import Foundation

/// Implementation of the `stringify` macro, which takes an expression
/// of any type and produces a tuple containing the value of that expression
/// and the source code that produced the value. For example
///
///     #stringify(x + y)
///
///  will expand to
///
///     (x + y, "x + y")

public struct StorableMacro: AccessorMacro, PeerMacro {

    // ----------- ACCESSOR (getter/setter) -----------
    public static func expansion(
        of node: AttributeSyntax,
        providingAccessorsOf decl: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {

        guard let varDecl = decl.as(VariableDeclSyntax.self),
              let binding = varDecl.bindings.first,
              let identifier = binding.pattern.as(IdentifierPatternSyntax.self)
        else {
            throw MacroError.message("@Storable can only be applied to stored vars")
        }

        let keyName = "\(identifier.identifier.text.capitalized)Key"

        let getter: AccessorDeclSyntax =
        """
        get { 
            guard let service = application.storage[\(raw: keyName).self] else {
                fatalError("Storable value for key \(raw: keyName) not found")
            }
            return service
        }
        """

        let setter: AccessorDeclSyntax =
        """
        nonmutating set {
            application.storage[\(raw: keyName).self] = newValue
        }
        """

        return [getter, setter]
    }

    // ----------- PEER (StorageKey generator) -----------
    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf decl: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {

        guard let varDecl = decl.as(VariableDeclSyntax.self),
              let binding = varDecl.bindings.first,
              let identifier = binding.pattern.as(IdentifierPatternSyntax.self),
              let type = binding.typeAnnotation?.type
        else {
            throw MacroError.message("@Storable must be used on typed properties")
        }

        let keyName = "\(identifier.identifier.text.capitalized)Key"

        let storageKey: DeclSyntax =
        """
        private struct \(raw: keyName): StorageKey {
            typealias Value = \(type)
        }
        """

        return [storageKey]
    }
}

@main
struct StorablePlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        StorableMacro.self
    ]
}

enum MacroError: Error, CustomStringConvertible {
    case message(String)

    var description: String {
        switch self {
        case .message(let msg):
            return msg
        }
    }
}
