-- uart_rx.vhd: UART controller - receiving (RX) side
-- Author: Martin Kandera (xkande00)

library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;



-- Entity declaration (DO NOT ALTER THIS PART!)
entity UART_RX is
   port(
       CLK      : in std_logic;
       RST      : in std_logic;
       DIN      : in std_logic;
       DOUT     : out std_logic_vector(7 downto 0);
       DOUT_VLD : out std_logic
   );
end entity;



-- Architecture implementation (INSERT YOUR IMPLEMENTATION HERE)
architecture behavioral of UART_RX is
   signal  sig1   : std_logic_vector(4 downto 0);
   signal  sig2   : std_logic_vector(3 downto 0);
   signal  sig3   : std_logic;
   signal  sig4   : std_logic;
   signal  dvld   : std_logic;
begin

   -- Instance of RX FSM
   fsm: entity work.UART_RX_FSM
   port map (
      CLK      =>  CLK,
      RST      =>  RST,
      DIN      =>  DIN,
      DOUT_VLD =>  dvld,
      SIG1     =>  sig1,
      SIG2     =>  sig2,
      SIG3     =>  sig3,
      SIG4     =>  sig4
   );
   DOUT_VLD <= dvld;

   p_cnt2: process(CLK, RST, sig4) begin
      if (RST = '1' or sig4 = '0') then
         sig2 <= "0000";
      elsif rising_edge(CLK) then
         if (sig1(4) = '1' and sig4 = '1') then
            sig2 <= sig2 + 1;
         end if;
      end if;
   end process;

   p_cnt: process(CLK, RST, sig3, sig4) begin
      if (RST = '1' or sig3 = '0') then
         sig1 <= "00000";
      elsif rising_edge(CLK) then
         if (sig1(4) = '1' and sig4 = '1') then
            sig1 <= "00001";
         else
            sig1 <= sig1 + 1;
         end if;
      end if;
   end process;

   p_dmx_reg: process(CLK, RST, DIN, sig2, sig3, sig4) begin
      if (RST = '1') then
         DOUT <= (others => '0');
      elsif rising_edge(CLK) then
         if (sig1(4) = '1' and sig4 = '1') then
            case sig2 is
               when "0000" => DOUT(0) <= DIN;
               when "0001" => DOUT(1) <= DIN;
               when "0010" => DOUT(2) <= DIN;
               when "0011" => DOUT(3) <= DIN;
               when "0100" => DOUT(4) <= DIN;
               when "0101" => DOUT(5) <= DIN;
               when "0110" => DOUT(6) <= DIN;
               when "0111" => DOUT(7) <= DIN;
               when others => null;
            end case;
         end if;
      end if;
   end process;

end architecture behavioral;