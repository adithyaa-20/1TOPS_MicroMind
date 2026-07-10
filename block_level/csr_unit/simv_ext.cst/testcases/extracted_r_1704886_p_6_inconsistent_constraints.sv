class c_1704886_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704886_6;
    c_1704886_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx1zz1zxxz0zzx0z0z10x0x0zxx1xzxzzzxxzzzzxzxxxxzxzzzxxzxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
