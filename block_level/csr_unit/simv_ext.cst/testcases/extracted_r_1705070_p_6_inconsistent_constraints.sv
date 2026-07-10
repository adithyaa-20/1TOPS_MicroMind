class c_1705070_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705070_6;
    c_1705070_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx1111101z1xz11z00110xxz1x001xxzzxxzxxxxxxzxxzxxzzzzzxxzzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
