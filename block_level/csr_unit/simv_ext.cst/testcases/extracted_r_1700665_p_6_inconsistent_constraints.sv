class c_1700665_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700665_6;
    c_1700665_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx01101x1x010zzzx0zxzxxxx1x1xz1zxzzxzxxxzzxzzxzxzxxxzzzzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
