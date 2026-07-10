class c_1700776_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700776_6;
    c_1700776_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x1x1xz0z0110xx1001x11x1xx0001xxzzzxxxxxzzxzxxzxzxzzxzzzxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
