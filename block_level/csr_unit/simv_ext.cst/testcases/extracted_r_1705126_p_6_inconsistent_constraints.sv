class c_1705126_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705126_6;
    c_1705126_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1xxxz01011z01001zx1z1x0zzx00z1xxxzxzzxxxzxzxzxzzxxxzzzzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
