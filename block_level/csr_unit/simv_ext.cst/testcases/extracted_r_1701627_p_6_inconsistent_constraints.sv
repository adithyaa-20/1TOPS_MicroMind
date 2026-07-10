class c_1701627_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701627_6;
    c_1701627_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx1xz1z00z11z0zxxx1xxx0zzx1xz00xxzxxxxzzzxxzzzxxzzxxxzxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
