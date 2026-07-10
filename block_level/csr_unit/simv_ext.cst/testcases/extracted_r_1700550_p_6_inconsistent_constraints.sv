class c_1700550_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700550_6;
    c_1700550_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0001011zzz110x0z1z0x1x00zx11x1zzxxzxxxxzxzxxzxzxzzxxzzxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
