library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity bram is
    Port (
        clk : in std_logic;
        Addr_bram : in std_logic_vector(15 downto 0);
        EN_bram : in std_logic;
        dout_bram : out std_logic_vector(31 downto 0);
        RST_bram : in std_logic;
        din_bram : in std_logic_vector(31 downto 0);
        WEB_bram : in std_logic_vector(3 downto 0)
    );
end bram;

architecture Behavioral of bram is
    type ram_type is array (0 to 100) of std_logic_vector(31 downto 0);
    signal BRAM : ram_type := (
    36=>X"00000001",38=>std_logic_vector(to_signed(-1,32)),
    39=>X"00000001",41=>std_logic_vector(to_signed(-1,32)),
    42=>X"00000001",44=>std_logic_vector(to_signed(-1,32)),
    0=>X"00000000",1=>std_logic_vector(to_signed(84,32)),2=>std_logic_vector(to_signed(178,32)),
    6=>std_logic_vector(to_signed(103,32)),7=>std_logic_vector(to_signed(241,32)),8=>std_logic_vector(to_signed(253,32)),
    12=>std_logic_vector(to_signed(253,32)),13=>std_logic_vector(to_signed(253,32)),14=>std_logic_vector(to_signed(253,32)),
    35 => std_logic_vector(to_signed(2,32)),others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if RST_bram = '1' then
                BRAM <= (others => (others => '0'));
            elsif EN_bram = '1' then
                if WEB_bram = "0000" then
                    dout_bram <= BRAM(to_integer(signed(Addr_bram)));
                else
                    BRAM(to_integer(signed(Addr_bram))) <= din_bram;
                end if;
            end if;
        end if;
    end process;
end Behavioral;
