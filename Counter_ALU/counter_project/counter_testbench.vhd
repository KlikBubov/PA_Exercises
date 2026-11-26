library IEEE;
use IEEE.std_logic_1164.all;

entity testbench_template is
end entity;

architecture testbench of testbench_template is

  constant CLK_PERIOD : time := 10 ns;
  signal clk       : std_logic := '0';
  signal count_out : std_logic_vector(9 downto 0);

begin
  tb_component : entity work.template_entity(template_arch)
    port map (
      input_port  => clk,
      output_port => count_out
    );

  clk_process : process
  begin
    for i in 1 to 1050 loop
      clk <= '0';
      wait for CLK_PERIOD / 2;
      clk <= '1';
      wait for CLK_PERIOD / 2;
    end loop;
    wait;
  end process;
  stimulus : process
  begin
    wait for CLK_PERIOD;
    assert count_out = "0000000001"
      report "Counter did not increment to 1 after first clock cycle."
      severity error;

    wait for CLK_PERIOD;
    assert count_out = "0000000010"
      report "Counter did not increment to 2 after second clock cycle."
      severity error;

    wait for CLK_PERIOD;
    assert count_out = "0000000011"
      report "Counter did not increment to 3 after third clock cycle."
      severity error;

    wait for 7 * CLK_PERIOD;
    assert count_out = "0000001010"
      report "Counter did not reach 10 after 10 clock cycles."
      severity error;

    wait for 1014 * CLK_PERIOD;
    assert count_out = "0000000000"
      report "Counter did not overflow to 0 after 1024 clock cycles."
      severity error;

    report "Test done. All checks passed." 
    severity note;
    wait;
  end process;

end testbench;