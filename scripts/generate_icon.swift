#!/usr/bin/env swift
import AppKit
import SwiftUI

struct AppIconCanvas: View {
    var body: some View {
        ZStack {
            // Apple HIG macOS 11+ squircle: 824x824 centered inside 1024x1024 transparent canvas
            ZStack {
                // Base dark-slate body matching MiniCalendar UI (#373C42 -> #25292F)
                RoundedRectangle(cornerRadius: 186, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.235, green: 0.263, blue: 0.300),
                                Color(red: 0.145, green: 0.165, blue: 0.192)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                VStack(spacing: 0) {
                    // Top coral-red calendar header
                    ZStack {
                        LinearGradient(
                            colors: [
                                Color(red: 0.99, green: 0.40, blue: 0.33),
                                Color(red: 0.89, green: 0.25, blue: 0.20)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )

                        HStack {
                            binderClip
                            Spacer()
                            Image(systemName: "moon.stars.fill")
                                .symbolRenderingMode(.hierarchical)
                                .font(.system(size: 58, weight: .semibold))
                                .foregroundStyle(Color(red: 1.0, green: 0.95, blue: 0.90))
                            Spacer()
                            binderClip
                        }
                        .padding(.horizontal, 146)
                        .offset(y: 4)
                    }
                    .frame(height: 228)
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(Color.black.opacity(0.24))
                            .frame(height: 3)
                    }

                    // 4 x 3 calendar grid echoing Today circle + Solar-Term blue cells
                    VStack(spacing: 46) {
                        HStack(spacing: 52) {
                            gridTile(style: .muted)
                            gridTile(style: .normal)
                            gridTile(style: .normal)
                            gridTile(style: .solarTerm)
                        }
                        HStack(spacing: 52) {
                            gridTile(style: .normal)
                            gridTile(style: .today)
                            gridTile(style: .normal)
                            gridTile(style: .normal)
                        }
                        HStack(spacing: 52) {
                            gridTile(style: .normal)
                            gridTile(style: .solarTerm)
                            gridTile(style: .normal)
                            gridTile(style: .muted)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                }
                .clipShape(RoundedRectangle(cornerRadius: 186, style: .continuous))

                // Specular inner rim highlight
                RoundedRectangle(cornerRadius: 186, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.34),
                                Color.white.opacity(0.10),
                                Color.white.opacity(0.04)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 4
                    )
            }
            .frame(width: 824, height: 824)
            .compositingGroup()
            .shadow(color: Color.black.opacity(0.32), radius: 24, x: 0, y: 14)
        }
        .frame(width: 1024, height: 1024)
    }

    private var binderClip: some View {
        ZStack {
            Capsule(style: .continuous)
                .fill(Color.black.opacity(0.25))
                .frame(width: 34, height: 68)
                .offset(y: 4)

            Capsule(style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white,
                            Color(red: 0.87, green: 0.90, blue: 0.94)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 28, height: 62)
        }
    }

    private enum TileStyle {
        case muted
        case normal
        case solarTerm
        case today
    }

    @ViewBuilder
    private func gridTile(style: TileStyle) -> some View {
        switch style {
        case .muted:
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white.opacity(0.11))
                .frame(width: 102, height: 92)
        case .normal:
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white.opacity(0.25))
                .frame(width: 102, height: 92)
        case .solarTerm:
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.43, green: 0.68, blue: 0.87),
                            Color(red: 0.31, green: 0.54, blue: 0.73)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 102, height: 92)
        case .today:
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.99, green: 0.39, blue: 0.31),
                                Color(red: 0.90, green: 0.24, blue: 0.19)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 122, height: 122)
                    .shadow(color: Color(red: 0.95, green: 0.30, blue: 0.24).opacity(0.45), radius: 16, x: 0, y: 6)

                Circle()
                    .fill(Color.white.opacity(0.96))
                    .frame(width: 34, height: 34)
            }
            .frame(width: 102, height: 92)
        }
    }
}

@MainActor
func generateIcons() throws {
    let fm = FileManager.default
    let rootDir = URL(fileURLWithPath: fm.currentDirectoryPath)
    let resourcesDir = rootDir.appendingPathComponent("Resources", isDirectory: true)
    let iconsetDir = resourcesDir.appendingPathComponent("AppIcon.iconset", isDirectory: true)

    try? fm.removeItem(at: iconsetDir)
    try fm.createDirectory(at: iconsetDir, withIntermediateDirectories: true)

    let renderer = ImageRenderer(content: AppIconCanvas())
    renderer.scale = 1.0
    guard let masterImage = renderer.nsImage else {
        fatalError("Failed to render AppIconCanvas")
    }

    let specs: [(name: String, pixels: Int)] = [
        ("icon_16x16.png", 16),
        ("icon_16x16@2x.png", 32),
        ("icon_32x32.png", 32),
        ("icon_32x32@2x.png", 64),
        ("icon_128x128.png", 128),
        ("icon_128x128@2x.png", 256),
        ("icon_256x256.png", 256),
        ("icon_256x256@2x.png", 512),
        ("icon_512x512.png", 512),
        ("icon_512x512@2x.png", 1024)
    ]

    for spec in specs {
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: spec.pixels,
            pixelsHigh: spec.pixels,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            fatalError("Failed to create bitmap rep for \(spec.name)")
        }

        rep.size = NSSize(width: spec.pixels, height: spec.pixels)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        NSGraphicsContext.current?.imageInterpolation = .high
        masterImage.draw(
            in: NSRect(x: 0, y: 0, width: spec.pixels, height: spec.pixels),
            from: NSRect(x: 0, y: 0, width: 1024, height: 1024),
            operation: .copy,
            fraction: 1.0
        )
        NSGraphicsContext.restoreGraphicsState()

        guard let pngData = rep.representation(using: .png, properties: [:]) else {
            fatalError("Failed to encode PNG for \(spec.name)")
        }
        try pngData.write(to: iconsetDir.appendingPathComponent(spec.name))
    }

    if CommandLine.arguments.contains("--keep-preview") {
        let previewURL = resourcesDir.appendingPathComponent("AppIconPreview.png")
        try? fm.removeItem(at: previewURL)
        try fm.copyItem(
            at: iconsetDir.appendingPathComponent("icon_512x512@2x.png"),
            to: previewURL
        )
    }

    let icnsURL = resourcesDir.appendingPathComponent("AppIcon.icns")
    try? fm.removeItem(at: icnsURL)

    let proc = Process()
    proc.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
    proc.arguments = ["-c", "icns", iconsetDir.path, "-o", icnsURL.path]
    try proc.run()
    proc.waitUntilExit()

    guard proc.terminationStatus == 0 else {
        fatalError("iconutil failed with status \(proc.terminationStatus)")
    }

    try? fm.removeItem(at: iconsetDir)
    print("Generated \(icnsURL.path)")
}

try MainActor.assumeIsolated {
    try generateIcons()
}
