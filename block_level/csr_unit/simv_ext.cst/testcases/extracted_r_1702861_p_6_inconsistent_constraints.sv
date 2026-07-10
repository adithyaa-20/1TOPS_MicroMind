class c_1702861_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702861_6;
    c_1702861_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x101101x1x10xzx1x0xxx00zzz011xzxzzzzxxzxxzzzxxzzzzxxxzxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
