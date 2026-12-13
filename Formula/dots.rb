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
  version "0.6.0"
  license "MIT"

  # The configuration sync needs Git 2.43 or newer, which macOS does not ship.
  # dots also needs mise, which is not a dependency: most users run mise's own
  # installer, which updates itself (see caveats).
  depends_on "git"

  on_macos do
    on_arm do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.0/dots-0.6.0-darwin-arm64.tar.gz"
      sha256 "05e1f835c14b1900c4c3ef866ba80b7e12a7fbe635e3f2a3fb47e80117cc9a8b" # darwin-arm64
    end
    on_intel do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.0/dots-0.6.0-darwin-amd64.tar.gz"
      sha256 "af3d241993df71ce82850df781155e3e9aaa706b53c3ec96c318297c9d933394" # darwin-amd64
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.0/dots-0.6.0-linux-arm64.tar.gz"
      sha256 "199c10e27bdbd430b5918a7dd08ecf3864401f087f9f4b532928d3b5f879c6cc" # linux-arm64
    end
    on_intel do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.0/dots-0.6.0-linux-amd64.tar.gz"
      sha256 "ab4c846887708abe51be203f6beb1d6e5b5c140b752d88fba430ba89d980e67b" # linux-amd64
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
