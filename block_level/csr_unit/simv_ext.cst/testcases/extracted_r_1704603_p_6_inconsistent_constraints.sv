class c_1704603_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704603_6;
    c_1704603_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x100x101zzz011x1x10xzz1z0x00zxzzxxzxxxxzxxzxzxzzzzxzxzzxxxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
