class PortableMemory < Formula
  include Language::Python::Virtualenv

  desc "Open, vendor-neutral .mem format and tool for AI memory"
  homepage "https://github.com/MacPaw/portable-memory"
  url "https://files.pythonhosted.org/packages/b3/21/de414f773cddd99078d71d03ba18eaa08b8ee92d61b8e508777e8d67e40e/portable_memory-0.5.0.tar.gz"
  sha256 "838354ebd5b964e665d09d7ab888dc1ff2d2e94b76263596cad555c8b0aa6780"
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
