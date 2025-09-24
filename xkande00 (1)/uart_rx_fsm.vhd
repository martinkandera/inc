-- uart_rx_fsm.vhd: UART controller - finite state machine controlling RX side
-- Author(s): Martin Kandera (xkande00)

library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;



entity UART_RX_FSM is
port(
    --input
    CLK      : in std_logic;
    RST      : in std_logic;
    DIN      : in std_logic;
    SIG1     : in std_logic_vector(4 downto 0);
    SIG2     : in std_logic_vector(3 downto 0);
    --output
    SIG3     : out std_logic;
    SIG4     : out std_logic;
    DOUT_VLD : out std_logic
    );
end entity;



architecture behavioral of UART_RX_FSM is

    type ste is (wasf, wfs, inac, dar, vld);
    signal STT : ste := inac; 

begin

    prcs1 : process(CLK, RST)
    begin
        
        if(RST = '1')then
            STT <= inac;
        elsif(rising_edge(CLK))then
            case STT is
                
                when inac =>
                    if (DIN = '0') then
                        STT <= wasf;
                    end if;

                when dar =>
                    if (SIG2 = "1000") then
                        STT <= wfs;
                    end if;

                when wfs =>
                    if (SIG1 = "10000") then
                        STT <= vld;
                    end if;

                when wasf =>
                    if (SIG1 = "11000") then
                        STT <= dar;
                    end if;

                when vld =>
                    STT <= inac;

            end case;
        end if;
    end process;

    prcs2 : process(STT)
    begin
        case STT is

            when inac =>
                DOUT_VLD <= '0';
                SIG3 <= '0';
                SIG4 <= '0';
                
            when wasf | wfs =>
                DOUT_VLD <= '0';
                SIG3 <= '1';
                SIG4 <= '0';

            when dar =>
                DOUT_VLD <= '0';
                SIG3 <= '1';
                SIG4 <= '1';
                
            when vld =>
                DOUT_VLD <= '1';
                SIG3 <= '0';
                SIG4 <= '0';

        end case;
    end process;
    
end architecture behavioral;