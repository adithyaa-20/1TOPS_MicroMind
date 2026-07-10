class c_1701190_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701190_6;
    c_1701190_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx0z1xzzzzxz10010x111z1z0z11xz1xxxxzxzzxxxzzzzzxxzxxxxzxzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
