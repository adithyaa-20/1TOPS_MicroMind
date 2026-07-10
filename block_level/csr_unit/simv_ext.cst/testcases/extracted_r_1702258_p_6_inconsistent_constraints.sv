class c_1702258_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702258_6;
    c_1702258_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zx10z0x10zx1z10x000z1x1z0xzzx1zxzzxxzxzxxzzxxxzzzxzxzzzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
