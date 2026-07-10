class c_1704151_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704151_6;
    c_1704151_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x010z0x1zxxz00x010x1xz0zx001xzzxxxzxzzxxxxzxxzxzzzzzxxzxzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
