class c_1703739_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703739_6;
    c_1703739_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx00zx10x010xz0x1100011x0001zx1zzxzzxxxzxzxzxxxzzzzxzzxzzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
