class c_1702647_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702647_6;
    c_1702647_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0z1z011000xz0xzz10x000110000z0xxzxzxzzxxxzzxxzzzzzxzzxxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
