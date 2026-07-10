class c_1704441_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704441_6;
    c_1704441_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz11x01xzz1x0xzx1xz11zzx1000xz1zxzxzzxxzxxzxxzxxxzzzxzzxzzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
