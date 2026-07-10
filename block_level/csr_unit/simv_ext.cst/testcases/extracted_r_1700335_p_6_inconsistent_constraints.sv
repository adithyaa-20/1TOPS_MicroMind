class c_1700335_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700335_6;
    c_1700335_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0010x1zxx010z0xzx000011000xx0x0xxxzxzzxxxxxxxxzxzxxzxxzzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
