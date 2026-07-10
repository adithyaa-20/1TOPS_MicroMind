class c_1704028_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704028_6;
    c_1704028_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzxz1011111x0zzzxzz110z1xzxxx10zzxzxxzxzzxxxzzxxxzxxzzzzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
