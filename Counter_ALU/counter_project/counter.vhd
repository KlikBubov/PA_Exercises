library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity template_entity is
port(
  input_port : in  std_logic;
  output_port : out std_logic_vector(9 downto 0)
);
end entity;

architecture template_arch of template_entity is
  signal count : unsigned(9 downto 0) := (others => '0');

begin
  process(input_port)
  begin
    if rising_edge(input_port) then
      count <= count + 1;
    end if;
  end process;
  output_port <= std_logic_vector(count);
end template_arch;