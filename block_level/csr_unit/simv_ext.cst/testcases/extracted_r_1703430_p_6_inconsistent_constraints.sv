class c_1703430_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703430_6;
    c_1703430_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx1zz100x00xxz0xx1001011xzzzx11xzxxxzzxxxzzzxxxxxxzzzxxxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
