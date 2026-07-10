class c_1703441_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703441_6;
    c_1703441_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zzzzz0x101xz1z1zzzxxz0x0z1z1xzxzxzxxxxzzxzxxzzzzzzxzzxxxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
