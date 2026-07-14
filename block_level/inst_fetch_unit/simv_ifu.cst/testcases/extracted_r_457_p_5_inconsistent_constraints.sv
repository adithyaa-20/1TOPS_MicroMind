class c_457_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_457_5;
    c_457_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z00z0z0xxx10xz1zx1zx0xz0x0zzz0zxzxzzxzzxxzxzxzxzzxzzzzxzzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
