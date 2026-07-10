class c_1702200_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702200_6;
    c_1702200_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zz00xx0010x0xx10xxx11zz001111xxzxzxxxzxzxxzzxxzzxzxzzxxzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
