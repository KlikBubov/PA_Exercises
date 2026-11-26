library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity alu_entity is
port(
  in_a : in std_logic_vector(31 downto 0);
  in_b : in std_logic_vector(31 downto 0);
  alu_op : in std_logic_vector(2 downto 0);
  result : out std_logic_vector(31 downto 0)
);
end entity;

architecture alu_arch of alu_entity is
  signal y : unsigned(31 downto 0) := (others => '0');

begin
  -- 000 ADD
  -- 001 AND
  -- 010 OR
  -- 011 SUBtract
  -- 100 XOR
  -- 101 Shift Right
  -- 110 Shift Left
  -- 111 Set Less Than (SLT)

  process(in_a, in_b, alu_op)
  begin
    case alu_op is
      when "000" => y <= unsigned(in_a) + unsigned(in_b);
      when "001" => y <= unsigned(in_a and in_b);
      when "010" => y <= unsigned(in_a or in_b);
      when "011" => y <= unsigned(in_a) - unsigned(in_b);
      when "100" => y <= unsigned(in_a xor in_b);
      when "101" => y <= shift_right(unsigned(in_a), to_integer(unsigned(in_b)));
      when "110" => y <= shift_left (unsigned(in_a), to_integer(unsigned(in_b)));
      when "111" => 
        if signed(in_a) < signed(in_b) then y <= (0 => '1', others => '0');
          else y <= (others=>'0');
        end if;
      when others => y <= (others=>'0');
    end case;
  end process;
  result <= std_logic_vector(y);
end alu_arch;