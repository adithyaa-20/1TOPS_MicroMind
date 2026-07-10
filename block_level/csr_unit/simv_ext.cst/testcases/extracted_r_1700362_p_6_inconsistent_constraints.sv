class c_1700362_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700362_6;
    c_1700362_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzxx1x01x0xx0010xz11zzzx000xx00zxxzxzxxxxxxxzxzxzzxxzxzxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
