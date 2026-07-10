class c_1704492_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704492_6;
    c_1704492_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz01011x001zx00xzzx11x11xz0z10zzzzxxzxxxxzxzxzxxzzxzzxzxzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
