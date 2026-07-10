class c_1703544_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703544_6;
    c_1703544_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz1001zxxz0zxx0xz00x1xx0xz10zx1xxxzzxzzzzzzzzxzxxzxzxxzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
