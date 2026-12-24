class Nectr < Formula
  desc "See what fills your Mac, clear caches safely, and remove apps"
  homepage "https://github.com/later-stuff/nectr"
  url "https://github.com/later-stuff/nectr/releases/download/v0.5.0/nectr-0.5.0-macos-arm64.tar.gz"
  # Older Homebrew versions read "arm64" in the file name as version 64.
  version "0.5.0"
  sha256 "8ffd8a7c6f482085a6de6f052b93d58be0b1c5f1a3852c81c6a8b6f6f5957679"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  def install
    bin.install "nectr"
    prefix.install "licenses"
    generate_completions_from_executable(bin/"nectr", "completions")
  end

  test do
    assert_equal "nectr #{version}", shell_output("#{bin}/nectr --version").strip

    # A home folder of its own, so this never looks at real files.
    home = testpath/"home"
    old = home/"Library/Caches/old/file"
    old.write "data"
    (home/".Trash").mkpath
    touch old, mtime: Time.new(2020, 1, 1)
    ENV["HOME"] = home.realpath
    system bin/"nectr", "clean", "apps", "--apply", "--yes"
    refute_path_exists old
    system bin/"nectr", "undo"
    assert_equal "data", old.read
  end
end
