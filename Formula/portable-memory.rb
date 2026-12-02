class PortableMemory < Formula
  include Language::Python::Virtualenv

  desc "Open, vendor-neutral .mem format and tool for AI memory"
  homepage "https://github.com/MacPaw/portable-memory"
  url "https://files.pythonhosted.org/packages/59/58/b16209aaeb88552331a50063f43ea068d4416eb4842ca0fd6b908fca3c62/portable_memory-0.4.0.tar.gz"
  sha256 "ba379548cd9122b0bb3ee5cfa7105e390effd7a168d89b0a1bcd2ff3639e715a"
  license "MIT"
  head "https://github.com/MacPaw/portable-memory.git", branch: "main"

  depends_on "python@3.14"

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mem --version")

    # What the standard memory-export prompt returns in ChatGPT, Claude or Gemini.
    (testpath/"export.txt").write <<~TEXT
      ```
      [2026-01-05] - Prefers concise answers with code examples
      [2026-02-11] - Maintains Swift and Python SDKs for an open memory format
      ```
    TEXT

    mem_bundle = testpath/"my-memory.mem"
    output = shell_output("#{bin}/mem paste #{testpath}/export.txt --out #{mem_bundle} --source test")
    assert_match "2 episodes", output
    assert_path_exists mem_bundle/"manifest.json"
    assert_path_exists mem_bundle/"CHECKSUMS"

    assert_match "OK", shell_output("#{bin}/mem validate #{mem_bundle}")
    assert_match "integrity:   OK", shell_output("#{bin}/mem inspect #{mem_bundle}")
    assert_match "Prefers concise answers", shell_output("#{bin}/mem render #{mem_bundle}")

    # Tampering with a record must fail integrity verification.
    inreplace mem_bundle/"items/episode.jsonl", "concise", "verbose"
    assert_match "FAIL", shell_output("#{bin}/mem validate #{mem_bundle} 2>&1", 1)
  end
end
