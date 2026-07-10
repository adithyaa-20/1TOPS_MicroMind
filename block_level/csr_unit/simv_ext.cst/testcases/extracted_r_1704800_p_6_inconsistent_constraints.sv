class c_1704800_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704800_6;
    c_1704800_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx0x0xx1zzz1xx00xx100xx0zz011xxxxzxzzxxxzzzxzzzxxzxzzzxxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
