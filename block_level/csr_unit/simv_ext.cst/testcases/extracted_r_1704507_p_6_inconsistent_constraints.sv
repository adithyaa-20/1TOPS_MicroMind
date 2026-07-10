class c_1704507_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704507_6;
    c_1704507_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx0zx0x01zxx0xz10zx11zzxx00zx10zzxzzxzzzzxxxxzzxxzxxzxzzzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
