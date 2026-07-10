class c_1701749_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701749_6;
    c_1701749_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z110xx11zz10xz1010zxz11z0zz1zxzzzxzzzzxxxzzxzzxzxzzzxzzxzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
