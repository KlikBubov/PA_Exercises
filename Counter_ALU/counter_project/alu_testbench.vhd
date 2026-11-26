library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity alu_testbench_entity is
end entity;

architecture alu_testbench of alu_testbench_entity is
  signal in_a_bench : std_logic_vector(31 downto 0) := (others => '0');
  signal in_b_bench : std_logic_vector(31 downto 0) := (others => '0');
  signal alu_op_bench : std_logic_vector (2 downto 0) := (others => '0');
  signal result_bench : std_logic_vector (31 downto 0);
begin
  alu:entity work.alu_entity(alu_arch)
    port map (
      in_a => in_a_bench,
      in_b => in_b_bench,
      alu_op => alu_op_bench,
      result => result_bench
    );

  stimulus : process
  begin

    ----ADD----
    in_a_bench <= std_logic_vector(to_unsigned(6, 32));
    in_b_bench <= std_logic_vector(to_unsigned(7, 32));
    alu_op_bench <= "000";
    wait for 10 ns;    
    assert result_bench = std_logic_vector(to_unsigned(13, 32))
      report "ADD 6+7 failed" severity error;

    ----ADD Overflow----
    in_a_bench <= x"FFFFFFFF";
    in_b_bench <= x"00000001";
    alu_op_bench <= "000";
    wait for 10 ns;
    assert result_bench = x"00000000"
      report "ADD Overflow failed" severity error;

    ----AND----
    in_a_bench <= x"0F0F0F0F";
    in_b_bench <= x"F0F0F0F0";
    alu_op_bench <= "001";
    wait for 10 ns;
    assert result_bench = x"00000000"
      report "AND failed" severity error;

    ----OR----
    alu_op_bench <= "010";
    wait for 10 ns;
    assert result_bench = x"FFFFFFFF"
      report "OR failed" severity error;

    ----XOR----
    alu_op_bench <= "100";
    wait for 10 ns;
    assert result_bench = x"FFFFFFFF"
      report "XOR failed" severity error;

    ----SUB----
    in_a_bench <= std_logic_vector(to_unsigned(10, 32));
    in_b_bench <= std_logic_vector(to_unsigned(4, 32));
    alu_op_bench <= "011";
    wait for 10 ns;
    assert result_bench = std_logic_vector(to_unsigned(6, 32))
      report "SUB 10-4 failed" severity error;

    ----SUB Negative----
    in_a_bench <= std_logic_vector(to_unsigned(3, 32));
    in_b_bench <= std_logic_vector(to_unsigned(10, 32));
    alu_op_bench <= "011";
    wait for 10 ns;
    assert result_bench = x"FFFFFFF9"
      report "SUB 3-10 failed" severity error;

    ----SHR----
    in_a_bench   <= x"80000000";
    in_b_bench   <= std_logic_vector(to_unsigned(1, 32));
    alu_op_bench <= "101";
    wait for 10 ns;
    assert result_bench = x"40000000"
      report "SHR failed" severity error;

    ----SHL----
    in_a_bench   <= x"00000001";
    in_b_bench   <= std_logic_vector(to_unsigned(4, 32));
    alu_op_bench <= "110";
    wait for 10 ns;
    assert result_bench = x"00000010"
      report "SHR failed" severity error;

    ----SLT----
    in_a_bench   <= x"FFFFFFFF";
    in_b_bench   <= x"00000001";
    alu_op_bench <= "111";
    wait for 10 ns;
    assert result_bench = x"00000001"
      report "SLT (-1 < 1) failed" severity error;

    in_a_bench   <= x"00000001";
    in_b_bench   <= x"FFFFFFFF";
    alu_op_bench <= "111";
    wait for 10 ns;
    assert result_bench = x"00000000"
      report "SLT (1 < -1) failed" severity error;

    in_a_bench   <= std_logic_vector(to_unsigned(5, 32));
    in_b_bench   <= std_logic_vector(to_unsigned(5, 32));
    alu_op_bench <= "111";
    wait for 10 ns;
    assert result_bench = x"00000000"
      report "SLT (equal) failed" severity error;

    report "Test finished" severity note;
    wait;
  end process;
end alu_testbench;


