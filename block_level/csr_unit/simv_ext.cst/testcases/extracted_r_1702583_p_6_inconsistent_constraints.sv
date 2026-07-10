class c_1702583_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702583_6;
    c_1702583_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzzx000z0z1z00xx1z1xzxx10111zx1zxzzzxzzxzxxzzxxxzxxxxzxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
