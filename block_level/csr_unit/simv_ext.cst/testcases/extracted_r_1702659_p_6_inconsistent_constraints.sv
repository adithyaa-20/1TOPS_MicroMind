class c_1702659_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702659_6;
    c_1702659_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xxzxxxx0x0x1xxz11z011x0xzx100zxzxxzxzxxzxxzxzzxxxxxxzzxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
