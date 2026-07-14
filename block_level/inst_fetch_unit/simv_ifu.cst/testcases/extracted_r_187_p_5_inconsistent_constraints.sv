class c_187_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_187_5;
    c_187_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xz101zx0zzx01zz0z010zzz01xxxz1zzxxzzzzzzxxzzzzzzxzxzxzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
