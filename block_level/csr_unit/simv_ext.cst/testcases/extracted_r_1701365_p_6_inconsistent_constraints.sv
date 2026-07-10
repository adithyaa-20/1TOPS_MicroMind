class c_1701365_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701365_6;
    c_1701365_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xx1x1x1xzz11zxx10001x1xx1zxzx0zzxzzzxxxxxzzxxzxxzxzxxxzzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
