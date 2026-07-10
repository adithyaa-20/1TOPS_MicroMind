class c_1702389_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702389_6;
    c_1702389_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz0zz1xzzxz11011110xx1zx1xx10xxxzzxxxzxxxzzxzzxxxxzzxxxzzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
