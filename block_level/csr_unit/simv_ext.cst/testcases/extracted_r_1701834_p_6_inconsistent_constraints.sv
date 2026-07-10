class c_1701834_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701834_6;
    c_1701834_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xxxz01x0zz00z00x1x110xx1z0zzx1xzzzzxzxxzxzzzzzzxzxxzxzxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
