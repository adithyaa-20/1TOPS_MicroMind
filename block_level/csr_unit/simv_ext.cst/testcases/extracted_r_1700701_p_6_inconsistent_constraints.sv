class c_1700701_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700701_6;
    c_1700701_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x100x00z01z1z0x0z1xzzzx0x0xzx0xxxxxxzxxzzzxzxxzxxzxzxzzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
