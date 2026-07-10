class c_1700080_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700080_6;
    c_1700080_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00xxxz100001x1z1z100x11xz1xz1x1zxxxxzzxxxzzxxzzxzxxzxxzxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
