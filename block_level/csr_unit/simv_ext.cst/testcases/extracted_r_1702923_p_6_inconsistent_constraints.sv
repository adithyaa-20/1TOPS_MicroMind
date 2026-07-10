class c_1702923_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702923_6;
    c_1702923_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxz1001xz0z01000101z00xzzzz0zxzzzxzxxzzxxzzzxzzzzxxzzzzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
