class c_1700094_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700094_6;
    c_1700094_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zxxz110000xx1zzz0zzx001x01101zzzxxxzzxzxxxzxzzxxxzzzxxzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
