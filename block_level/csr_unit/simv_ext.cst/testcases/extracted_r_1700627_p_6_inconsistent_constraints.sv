class c_1700627_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700627_6;
    c_1700627_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz011xxxzzx00zz001xz111101zz00zzxxzzzxzzzzzzzzxxzxzzzzzzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
