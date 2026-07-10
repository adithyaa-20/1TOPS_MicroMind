class c_1702557_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702557_6;
    c_1702557_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx111x111z1x11x0z0z000x10xz01xxzxxzzzxxxxxzzxxzzzzxxxzxxzxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
