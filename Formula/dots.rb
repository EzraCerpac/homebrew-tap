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
  version "0.6.1"
  license "MIT"

  # The configuration sync needs Git 2.43 or newer, which macOS does not ship.
  # dots also needs mise, which is not a dependency: most users run mise's own
  # installer, which updates itself (see caveats).
  depends_on "git"

  on_macos do
    on_arm do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.1/dots-0.6.1-darwin-arm64.tar.gz"
      sha256 "27865819aaa0f4a278f9dabb7a07138a84354607921ba0c4c350954f2268a6d4" # darwin-arm64
    end
    on_intel do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.1/dots-0.6.1-darwin-amd64.tar.gz"
      sha256 "b180439f3a178c873cfa7d002b9b53eba242a4b5cc41baab4ff6f97e48b2ef84" # darwin-amd64
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.1/dots-0.6.1-linux-arm64.tar.gz"
      sha256 "11993152f9267067134ec4ae8fd606539bb48d71daafac44bf47d702b1b5da70" # linux-arm64
    end
    on_intel do
      url "https://github.com/EzraCerpac/dots/releases/download/v0.6.1/dots-0.6.1-linux-amd64.tar.gz"
      sha256 "403e0083f2347767f7aafe3d7b3ebb2577e916f5c05ee0791eef4892d8405a6a" # linux-amd64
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
