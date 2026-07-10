class c_1702523_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702523_6;
    c_1702523_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011xx11010x1000010x01zzx1zz0z1x1zxzzzxxzxxxzxxzxzxzxzxzzxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
