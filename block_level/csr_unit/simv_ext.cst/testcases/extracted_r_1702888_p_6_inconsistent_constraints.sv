class c_1702888_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702888_6;
    c_1702888_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1xzzz0x0x0zzzzzxx0z0z101x10xzxzzzzxzxxzzxzxzzzxzzxxxzxxxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
