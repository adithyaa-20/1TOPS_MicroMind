class c_1702913_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702913_6;
    c_1702913_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz1xxzxxzx01x1xz001011xxz1z1xz0zzzzzxzxxxzzzzxzzxxxzxzzzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
