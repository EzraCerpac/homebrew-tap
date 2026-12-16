# typed: strict
# frozen_string_literal: true

# Reviewed source of the tap's Formula/dots.rb. For each release,
# packaging/build-release renders this file with the release's version and
# checksums into the dots.rb release asset. The release workflow copies that
# asset to Formula/dots.rb in EzraCerpac/homebrew-tap after publication. Keep the
# platform comment at the end of each sha256 line: the renderer matches on it.
class Dots < Formula
  desc "Keep machines in the state a mise configuration declares"
  homepage "https://github.com/EzraCerpac/dots"
  version "0.6.2"
  license "MIT"

  # The configuration sync needs Git 2.43 or newer, which macOS does not ship.
  # dots also needs mise, which is not a dependency: most users run mise's own
  # installer, which updates itself (see caveats).
  depends_on "git"

  on_macos do
    on_arm do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.2/dots-0.6.2-darwin-arm64.tar.gz"
      sha256 "694a5f526348922f87503315940cf4031968d8b4f553a567b2edb27d29b0b70d" # darwin-arm64
    end
    on_intel do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.2/dots-0.6.2-darwin-amd64.tar.gz"
      sha256 "94d3bee2f964b57ea301f6cda079d4c352a594bf6ce5c3bba53fe68e0774476f" # darwin-amd64
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.2/dots-0.6.2-linux-arm64.tar.gz"
      sha256 "76e487d56de68c1e8b892d4bae9ea2609cc93c74aa5d68e7463b4d7dda0edce5" # linux-arm64
    end
    on_intel do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.2/dots-0.6.2-linux-amd64.tar.gz"
      sha256 "c829fbc04cbe3e550ed40e34df9b93dcd21f9a1530c33044deb1072d0e6264fa" # linux-amd64
    end
  end

  def install
    # Homebrew stages the archive from its sole top-level directory, bin/.
    bin.install "dots"
    generate_completions_from_executable(bin/"dots", "completions")
  end

  def caveats
    <<~EOS
      dots runs everything through mise, which this formula does not install.
      Install it from https://mise.jdx.dev, or with `brew install mise`.

      dots links its agent skill into ~/.claude/skills/dots and
      ~/.agents/skills/dots the first time it runs (set DOTS_SKILL_LINKS=0
      to opt out). After `brew uninstall dots`, remove those links:
        rm ~/.claude/skills/dots ~/.agents/skills/dots
    EOS
  end

  test do
    assert_equal "dots #{version} (homebrew)\n", shell_output("#{bin}/dots --version")
    { bash: bash_completion/"dots", zsh: zsh_completion/"_dots", fish: fish_completion/"dots.fish" }.each do |shell, path|
      assert_predicate path, :file?
      assert_equal shell_output("#{bin}/dots completions #{shell}").b, path.binread
    end
  end
end
