class c_1702842_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702842_6;
    c_1702842_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001011xz0xz0zx010x11z0z10011z1z0xxxzxxzzzzxxxxzzxxxzzzxzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
