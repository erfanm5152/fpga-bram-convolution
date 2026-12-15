library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity bram_tb is
end bram_tb;

architecture Behavioral of bram_tb is
    -- Component Declaration
    component bram
        Port (
            clk : in std_logic;
            Addr_bram : in std_logic_vector(15 downto 0);
            EN_bram : in std_logic;
            dout_bram : out std_logic_vector(31 downto 0);
            RST_bram : in std_logic;
            din_bram : in std_logic_vector(31 downto 0);
            WEB_bram : in std_logic_vector(3 downto 0)
        );
    end component;
    
    component bram_multiplier 
    Port ( 
        clk : in  STD_LOGIC;
        Addr_bram   : out std_logic_vector(15 downto 0);
        EN_bram     : out STD_LOGIC := '0';
        dout_bram   : in  std_logic_vector(31 downto 0);
        RST_bram    : out STD_LOGIC := '1';
        din_bram    : out std_logic_vector(31 downto 0);
        WEB_bram    : out std_logic_vector(3 downto 0);
        Done        : out STD_LOGIC := '0';
        Start       : in  STD_LOGIC
    );
    end component;

    -- Signal Declarations
    signal clk : std_logic := '0';
    signal Addr_bram : std_logic_vector(15 downto 0) := (others => '0');
    signal EN_bram : std_logic := '0';
    signal dout_bram : std_logic_vector(31 downto 0);
    signal RST_bram : std_logic := '0';
    signal START : std_logic := '0';
    signal DONE : std_logic := '0';
    signal din_bram : std_logic_vector(31 downto 0) := (others => '0');
    signal WEB_bram : std_logic_vector(3 downto 0) := (others => '0');

begin
    -- Instantiate the Unit Under Test (UUT)
    uut: bram port map (
        clk => clk,
        Addr_bram => Addr_bram,
        EN_bram => EN_bram,
        dout_bram => dout_bram,
        RST_bram => RST_bram,
        din_bram => din_bram,
        WEB_bram => WEB_bram
    );
    uut_m:bram_multiplier port map (
            clk => clk,
            Addr_bram => Addr_bram,
            EN_bram => EN_bram,
            dout_bram => dout_bram,
            RST_bram => RST_bram,
            din_bram => din_bram,
            WEB_bram => WEB_bram,
            START => START,
            DONE => DONE
        );
        
    START <= '1';
    -- Clock process
    clk_process: process
    begin
        clk <= '0';
        wait for 5ns;
        clk <= '1';
        wait for 5ns;
    end process;
    
    
    
    

end Behavioral;