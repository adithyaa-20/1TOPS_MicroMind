class c_1704995_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704995_6;
    c_1704995_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz1x10xz0z11zxx10zzxx111z0zxx00zzxxzxxzzxxxzxzzzxxxxxzxxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
