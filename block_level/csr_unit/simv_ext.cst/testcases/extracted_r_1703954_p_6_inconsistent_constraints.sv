class c_1703954_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703954_6;
    c_1703954_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx10z010z1010z0z0zx0xzz0zzxxx00zxxzxxzxzzxzxzzxzzzzxzxzxxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
