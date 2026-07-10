class c_1700502_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700502_6;
    c_1700502_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxxz0z1x1xz010z1z110000zx001xx0zxxxzxzxzxzxzxxzzzzzxzxzzxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
