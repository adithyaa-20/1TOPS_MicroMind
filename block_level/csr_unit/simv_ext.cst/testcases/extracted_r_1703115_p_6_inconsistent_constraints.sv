class c_1703115_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703115_6;
    c_1703115_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11x0x0x0z1010z111zx0x1z1zz10x0xzxxxzxxxxxxzxzzxzzzxxzzzzzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
