class c_1704756_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704756_6;
    c_1704756_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1zx101z0x1zxx0101zxzx1z00xzz0zxxzxxzzzzxxxzzzzxxzxxxzxzxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
