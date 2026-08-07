class Kpf < Formula
  include Language::Python::Virtualenv

  desc "Kubernetes utility to improve kubectl port-forward reliability and usability"
  homepage "https://github.com/jessegoodier/kpf"
  url "https://files.pythonhosted.org/packages/5c/3b/a07c8210a24adb03b49e0e058cb69e5fd3ee3ae50fa9ddbd341e4ddfb28c/kpf-0.13.0.tar.gz"
  sha256 "abc7768606b94bd61a24a2cf076dae4216a37b8cbf4b3460a7006447040f7d4e"
  license "MIT"

  depends_on "python@3.14"

  def caveats
    <<~EOS
      kpfh is installed alongside kpf.
      Use kpfh to quickly reconnect to previously used port-forwards.
    EOS
  end

  def install
    virtualenv_create(libexec, "python3.14")

    # Install kpf and its dependencies directly from PyPI using wheels
    # This bypasses all the build system compatibility issues
    system libexec/"bin/python", "-m", "pip", "install", "--ignore-requires-python", "kpf==0.13.0"

    # Create binary symlinks
    bin.install_symlink libexec/"bin/kpf"
    bin.install_symlink libexec/"bin/kpfh"

    # Install shell completions
    bash_completion.install "src/kpf/completions/kpf.bash" => "kpf"
    zsh_completion.install "src/kpf/completions/_kpf" => "_kpf"
  end

  test do
    # Test that the kpf command exists and shows help
    assert_match "A better Kubectl Port-Forward", shell_output("#{bin}/kpf --help")

    # Test that the kpfh command exists and shows help
    assert_match "Usage:", shell_output("#{bin}/kpfh --help")

    # Test version output
    version_output = shell_output("#{bin}/kpf --version")
    assert_match "kpf 0.13.0", version_output
  end
end
