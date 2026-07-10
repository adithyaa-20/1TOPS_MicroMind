class c_1700762_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700762_6;
    c_1700762_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx11xx0zxz10xzzz0z0z1x0100xz00xxzzzzxxxxxzxzzxzzxxxxzxxzzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
