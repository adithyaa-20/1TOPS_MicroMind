class c_1704219_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704219_6;
    c_1704219_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0111x0z00xxz1z0x10z0zx0xxz10z0xzzzzzxzxxxzxxzxxxxxxxxxzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
